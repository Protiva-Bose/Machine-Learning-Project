import 'package:flutter/material.dart';

class EnglishMsgSpamDetectorApp extends StatefulWidget {
  const EnglishMsgSpamDetectorApp({super.key});

  @override
  State<EnglishMsgSpamDetectorApp> createState() => _EnglishMsgSpamDetectorAppState();
}

class _EnglishMsgSpamDetectorAppState extends State<EnglishMsgSpamDetectorApp> {
  final TextEditingController _controller = TextEditingController();

  bool analyzed = false;
  bool isSpam = false;
  double confidence = 0.0;
  List<String> reasons = [];

  void analyzeMessage() {
    final text = _controller.text.toLowerCase();

    final result = predictSpam(text);

    setState(() {
      analyzed = true;
      isSpam = result['isSpam'];
      confidence = result['confidence'];
      reasons = result['reasons'];
    });
  }
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  double senderScore = 0.7;

  String result = "";
  double probability = 0.0;
  Color resultColor = Colors.transparent;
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
      backgroundColor: Color(0xFF002171),
      appBar: AppBar(
        toolbarHeight: 90,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D47A1),Color(0xFF002171)],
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
          "Eng msg Spam Detector",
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
      body: SafeArea(
        child: Container(  decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF002171)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                _header(),
                const SizedBox(height: 24),
                _inputCard(),
                const SizedBox(height: 20),
                _analyzeButton(),
                const SizedBox(height: 24),
                if (analyzed) _resultCard(),
                if (analyzed) const SizedBox(height: 16),
                if (analyzed) _suggestionCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B2EFF), Color(0xFF38E6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.security, color: Colors.white, size: 40),
          SizedBox(height: 10),
          Text(
            'Smart Spam Detector',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
          colors: [Color(0xFF5B2EFF), Color(0xFF38E6FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paste SMS Message',
            style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 16),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Enter message here...',
              hintStyle: TextStyle(color: Colors.white,fontWeight: FontWeight.w700),
              filled: true,
              fillColor: Colors.black.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _analyzeButton() {
    return GestureDetector(
      onTap: analyzeMessage,
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF38E6FF), Color(0xFF5B2EFF)],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Center(
          child: Text(
            'Analyze Message',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSpam
              ? [Colors.redAccent, Colors.deepOrange]
              : [Colors.green, Colors.teal],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Text(
            isSpam ? '🚨 SPAM DETECTED' : '✅ SAFE MESSAGE',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: reasons
                .map(
                  (r) => Chip(
                label: Text(r),
                backgroundColor: Colors.black45,
              ),
            )
                .toList(),
          )
        ],
      ),
    );
  }

  Widget _suggestionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B2EFF), Color(0xFF38E6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggested Action',
            style: TextStyle(fontWeight: FontWeight.w800,color: Colors.white,fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            isSpam
                ? '⚠️ Do not click any links. Block and report the sender.'
                : '✔️ This message looks safe. No action needed.',
            style: TextStyle(color: Colors.white,fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ---------------- MOCK ML LOGIC ----------------

Map<String, dynamic> predictSpam(String text) {
  List<String> spamWords = ['win', 'free', 'offer', 'urgent', 'cash', 'prize'];
  List<String> reasons = [];

  int score = 0;

  for (var word in spamWords) {
    if (text.contains(word)) {
      score++;
      reasons.add('Contains "$word" keyword');
    }
  }

  if (text.contains('http') || text.contains('www')) {
    score++;
    reasons.add('Contains suspicious link');
  }

  bool isSpam = score >= 2;

  return {
    'isSpam': isSpam,
    'confidence': isSpam ? 0.85 : 0.15,
    'reasons': reasons.isEmpty ? ['No suspicious patterns detected'] : reasons,
  };
}
