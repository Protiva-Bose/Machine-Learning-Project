import 'dart:math' as math;
import 'package:flutter/material.dart';

class BanglaEmailSpamDetectorApp extends StatefulWidget {
  const BanglaEmailSpamDetectorApp({super.key});

  @override
  State<BanglaEmailSpamDetectorApp> createState() => _BanglaEmailSpamDetectorAppState();
}

class _BanglaEmailSpamDetectorAppState extends State<BanglaEmailSpamDetectorApp>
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
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _colorAnimation = ColorTween(begin: Colors.transparent, end: Colors.transparent).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  int countLinks(String text) => RegExp(r'(http[s]?)://', caseSensitive: false).allMatches(text).length;

  int countWords(String text) => text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  int hasOffer(String text) {
    const offerWords = [
      "offer", "free", "deal", "discount",
      "অফার", "ফ্রি", "ডিল", "ছাড়", "উপহার"
    ];
    return offerWords.any((w) => text.toLowerCase().contains(w.toLowerCase())) ? 1 : 0;
  }

  int isAllCaps(String subject) => subject.isNotEmpty && subject == subject.toUpperCase() ? 1 : 0;

  int hasUrgency(String text) {
    const urgencyWords = [
      "urgent", "immediately", "now", "verify", "act fast", "limited time", "expire", "alert", "warning", "important",
      "জরুরি", "তাৎক্ষণিক", "এখন", "যাচাই", "দ্রুত", "সীমিত সময়", "মেয়াদ শেষ", "সতর্কতা", "সতর্কবাণী", "গুরুত্বপূর্ণ"
    ];
    return urgencyWords.any((w) => text.toLowerCase().contains(w.toLowerCase())) ? 1 : 0;
  }

  int hasAttachment(String text) {
    const attachmentWords = [
      "attached", "attachment", ".pdf", ".zip", ".exe", ".doc", "file attached", "see attachment",
      "সংযুক্ত", "অ্যাটাচমেন্ট", ".pdf", ".zip", ".exe", ".doc", "ফাইল সংযুক্ত", "সংযুক্ত দেখুন"
    ];
    return attachmentWords.any((w) => text.toLowerCase().contains(w.toLowerCase())) ? 1 : 0;
  }

  int isAIGenerated(String text) {
    final patterns = [
      RegExp(r'\bDear\s+\w+', caseSensitive: false),
      RegExp(r'\bBest regards\b', caseSensitive: false),
      RegExp(r'\bKindly\b', caseSensitive: false),
      RegExp(r'\bWe are pleased to inform you\b', caseSensitive: false),
      RegExp(r'\bYour attention is required\b', caseSensitive: false),
      RegExp(r'\bপ্রিয়\s+\w+', caseSensitive: false),
      RegExp(r'\bশুভেচ্ছা\b', caseSensitive: false),
      RegExp(r'\bদয়া করে\b', caseSensitive: false),
      RegExp(r'\bআমরা আপনাকে জানাতে খুশি\b', caseSensitive: false),
      RegExp(r'\bআপনার দৃষ্টি আকর্ষণ প্রয়োজন\b', caseSensitive: false),
    ];
    int count = patterns.where((p) => p.hasMatch(text)).length;
    return (text.length > 100 && count >= 2) ? 1 : 0;
  }
  //model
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
    if (numLinks > 2) reasons.add("Multiple links detected / একাধিক লিঙ্ক সনাক্ত করা হয়েছে");
    if (offer == 1) reasons.add("Contains 'offer' language / 'অফার' ভাষা রয়েছে");
    if (senderScore < 0.4) reasons.add("Low sender reputation / নিম্ন প্রেরকের খ্যাতি");
    if (allCaps == 1) reasons.add("Subject in ALL CAPS / বিষয় সব ক্যাপসে");
    if (urgency == 1) reasons.add("Urgency-inducing words / জরুরি-প্ররোচিত শব্দ");
    if (attachment == 1) reasons.add("Mentions attachments / সংযুক্তি উল্লেখ করা হয়েছে");
    if (aiGenerated == 1) reasons.add("Suspected AI-generated content / সন্দেহজনক AI-উত্পাদিত সামগ্রী");

    setState(() {
      probability = spamProb;
      result = spamProb >= 0.5
          ? "🚨 SPAM / PHISHING DETECTED / স্প্যাম / ফিশিং সনাক্ত করা হয়েছে"
          : "✅ SAFE MESSAGE / নিরাপদ বার্তা";
      resultColor = spamProb >= 0.5 ? Colors.red.shade100 : Colors.green.shade100;

      _colorAnimation = ColorTween(
        begin: Colors.transparent,
        end: resultColor,
      ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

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
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          "Bangla mail Spam Detector",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: clearInput,
            tooltip: 'Clear / পরিষ্কার',
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF002171)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
               SizedBox(height: 60,),
                _buildInputCard(
                  icon: Icons.subject,
                  label: "ইমেল বিষয় / Email Subject",
                  hint: "বিষয় লিখুন / Enter subject here",
                  controller: _subjectController,
                  maxLines: 2,
                ),

                const SizedBox(height: 10),

                _buildInputCard(
                  icon: Icons.email_outlined,
                  label: "ইমেল বডি / Email Body",
                  hint: "পুরো ইমেল এখানে পেস্ট করুন...",
                  controller: _bodyController,
                  maxLines: 16,
                ),

                const SizedBox(height: 20),

                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white.withOpacity(0.8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.security, color: Color(0xFF0D47A1), size: 28),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "প্রেরকের খ্যাতি স্কোর\nSender Reputation Score",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0D47A1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 6,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                            ),
                            child: Slider(
                              value: senderScore,
                              min: 0,
                              max: 1,
                              divisions: 10,
                              label: senderScore.toStringAsFixed(1),
                              activeColor: const Color(0xFF42A5F5),
                              inactiveColor: Colors.blue.shade200,
                              onChanged: (v) => setState(() => senderScore = v),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                ElevatedButton.icon(
                  icon: const Icon(Icons.analytics_outlined, size: 26),
                  label: const Text(
                    "বিশ্লেষণ করুন / Analyze",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: const Color(0x500D47A1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: detectSpam,
                ),

                const SizedBox(height: 32),

                if (result.isNotEmpty)
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        color: _colorAnimation.value ?? Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    probability >= 0.5
                                        ? Icons.dangerous_rounded
                                        : Icons.verified_user_rounded,
                                    size: 54,
                                    color: probability >= 0.5 ? Colors.red.shade700 : Colors.green.shade700,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      result,
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: probability >= 0.5
                                            ? Colors.red.shade900
                                            : Colors.green.shade900,
                                        height: 1.3,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: probability,
                                  minHeight: 12,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    probability >= 0.5 ? Colors.red.shade700 : Colors.green.shade600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "স্প্যাম সম্ভাবনা : ${(probability * 100).toStringAsFixed(1)}%",
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),

                              if (reasons.isNotEmpty) ...[
                                const Divider(height: 32, thickness: 1),
                                const Text(
                                  "সনাক্তকরণের কারণসমূহ :",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...reasons.map((r) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.arrow_right, color: Color(0xFF1976D2), size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(r, style: TextStyle(fontSize: 16,color: Colors.green.shade800,fontWeight: FontWeight.w700))),
                                    ],
                                  ),
                                )),
                              ],
                            ],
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
    );
  }

  Widget _buildInputCard({
    required IconData icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    required int maxLines,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: 1,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.white),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueGrey, width: 1.2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blueGrey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF0D47A1), width: 2),
          ),
          filled: true,
          fillColor: Colors.blue.shade100.withOpacity(0.2),
        ),
      ),
    );
  }
}