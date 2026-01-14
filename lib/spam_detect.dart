import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class SpamDetectorScreen extends StatefulWidget {
  const SpamDetectorScreen({super.key});

  @override
  State<SpamDetectorScreen> createState() => _SpamDetectorScreenState();
}

class _SpamDetectorScreenState extends State<SpamDetectorScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  double senderScore = 0.7;

  String result = "";
  double probability = 0.0;
  List<String> reasons = [];
  Color resultColor = Colors.transparent;

  late AnimationController _animationController;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  int countLinks(String text) =>
      RegExp(r'(http[s]?)://', caseSensitive: false).allMatches(text).length;

  int countWords(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  int hasOffer(String text) => text.toLowerCase().contains("offer") ? 1 : 0;

  int isAllCaps(String subject) =>
      subject.isNotEmpty && subject == subject.toUpperCase() ? 1 : 0;

  int hasUrgency(String text) {
    const urgencyWords = [
      "urgent",
      "immediately",
      "now",
      "verify",
      "act fast",
      "limited time",
      "expire",
      "alert",
      "warning",
      "important",
    ];
    return urgencyWords.any((w) => text.toLowerCase().contains(w)) ? 1 : 0;
  }

  int hasAttachment(String text) {
    const attachmentWords = [
      "attached",
      "attachment",
      ".pdf",
      ".zip",
      ".exe",
      ".doc",
      "file attached",
      "see attachment",
    ];
    return attachmentWords.any((w) => text.toLowerCase().contains(w)) ? 1 : 0;
  }

  int isAIGenerated(String text) {
    final patterns = [
      RegExp(r'\bDear\s+\w+', caseSensitive: false),
      RegExp(r'\bBest regards\b', caseSensitive: false),
      RegExp(r'\bKindly\b', caseSensitive: false),
      RegExp(r'\bWe are pleased to inform you\b', caseSensitive: false),
      RegExp(r'\bYour attention is required\b', caseSensitive: false),
    ];
    int count = patterns.where((p) => p.hasMatch(text)).length;
    if (text.length > 100 && count >= 2) return 1;
    return 0;
  }

  double calculateSpamLogit({
    required int numLinks,
    required int numWords,
    required int hasOffer,
    required double senderScore,
    required int allCaps,
    required int hasUrgency,
    required int hasAttachment,
    required int isAIGenerated,
  }) {
    const constCoef = -7.5358;
    const numLinksCoef = 0.9859;
    const numWordsCoef = -0.0003;
    const hasOfferCoef = 4.4315;
    const senderScoreCoef = -5.8553;
    const allCapsCoef = 3.4465;
    const hasUrgencyCoef = 3.6007;
    const hasAttachmentCoef = 4.3712;
    const isAIGeneratedCoef = 4.2772;

    return constCoef +
        numLinksCoef * numLinks +
        numWordsCoef * numWords +
        hasOfferCoef * hasOffer +
        senderScoreCoef * senderScore +
        allCapsCoef * allCaps +
        hasUrgencyCoef * hasUrgency +
        hasAttachmentCoef * hasAttachment +
        isAIGeneratedCoef * isAIGenerated;
  }

  void detectSpam() {
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();
    final text = '$subject\n$body';

    final numLinks = countLinks(text);
    final numWords = countWords(text);
    final offer = hasOffer(text);
    final allCaps = isAllCaps(subject);
    final urgency = hasUrgency(text);
    final attachment = hasAttachment(text);
    final aiGenerated = isAIGenerated(text);

    final logit = calculateSpamLogit(
      numLinks: numLinks,
      numWords: numWords,
      hasOffer: offer,
      senderScore: senderScore,
      allCaps: allCaps,
      hasUrgency: urgency,
      hasAttachment: attachment,
      isAIGenerated: aiGenerated,
    );

    final spamProb = 1 / (1 + math.exp(-logit));

    reasons = [];
    if (numLinks > 2) reasons.add("Multiple links detected");
    if (offer == 1) reasons.add("Contains 'offer' language");
    if (senderScore < 0.4) reasons.add("Low sender reputation");
    if (allCaps == 1) reasons.add("Subject in ALL CAPS");
    if (urgency == 1) reasons.add("Urgency-inducing words");
    if (attachment == 1) reasons.add("Mentions attachments");
    if (aiGenerated == 1) reasons.add("Suspected AI-generated content");

    setState(() {
      probability = spamProb;
      result = spamProb >= 0.5
          ? "🚨 SPAM / PHISHING DETECTED"
          : "✅ SAFE MESSAGE";
      resultColor = spamProb >= 0.5
          ? Colors.red.withOpacity(0.25)
          : Colors.green.withOpacity(0.25);

      _colorAnimation = ColorTween(begin: Colors.transparent, end: resultColor)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOut,
            ),
          );
      _animationController.forward(from: 0.0);
    });
  }

  void clearInput() {
    _subjectController.clear();
    _bodyController.clear();
    setState(() {
      senderScore = 0.7;
      result = "";
      probability = 0.0;
      reasons = [];
      resultColor = Colors.transparent;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF002171)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Eng mail Spam Detector",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: clearInput,
            tooltip: 'Clear',
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SizedBox(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF001F3F), Color(0xFF0A2C5A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 110, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 80),
                  TextField(
                    controller: _subjectController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Email Subject",
                      hintText: "Enter subject line here",
                      prefixIcon: Icon(Icons.subject, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _bodyController,
                    maxLines: 10,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Email Body",
                      hintText: "Paste email body here",
                      prefixIcon: Icon(Icons.email, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 30),

                  Row(
                    children: [
                      const Icon(Icons.security, color: Color(0xFF42A5F5)),
                      const SizedBox(width: 12),
                      const Text(
                        "Sender Reputation Score",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Slider(
                          value: senderScore,
                          min: 0,
                          max: 1,
                          divisions: 10,
                          label: senderScore.toStringAsFixed(1),
                          onChanged: (v) => setState(() => senderScore = v),
                        ),
                      ),
                      Text(
                        senderScore.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Analyze Button
                  ElevatedButton.icon(
                    icon: const Icon(Icons.search, size: 28),
                    label: const Text(
                      "Analyze Message",
                      style: TextStyle(fontSize: 18),
                    ),
                    onPressed: detectSpam,
                  ),
                  const SizedBox(height: 40),


                  if (result.isNotEmpty)
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _colorAnimation.value,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        (probability >= 0.5
                                                ? Colors.red
                                                : Colors.green)
                                            .withOpacity(0.4),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        probability >= 0.5
                                            ? Icons.warning_amber_rounded
                                            : Icons.check_circle,
                                        size: 52,
                                        color: probability >= 0.5
                                            ? Colors.redAccent
                                            : Colors.green,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          result,
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: probability >= 0.5
                                                ? Colors.red[300]
                                                : Colors.green[300],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  LinearProgressIndicator(
                                    value: probability,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      probability >= 0.5
                                          ? Colors.redAccent
                                          : Colors.green,
                                    ),
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Spam Probability: ${(probability * 100).toStringAsFixed(1)}%",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (reasons.isNotEmpty) ...[
                                    const SizedBox(height: 24),
                                    const Text(
                                      "Reasons for Detection:",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ...reasons.map(
                                      (r) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_right,
                                              color: Color(0xFF42A5F5),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                r,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
