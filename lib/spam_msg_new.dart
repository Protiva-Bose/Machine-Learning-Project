import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMS Spam Detector',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: SpamDetectorScreens(),
    );
  }
}

class SpamDetectorScreens extends StatefulWidget {
  @override
  _SpamDetectorScreensState createState() => _SpamDetectorScreensState();
}

class _SpamDetectorScreensState extends State<SpamDetectorScreens> {
  Map<String, int>? _vocab;
  Map<String, dynamic>? _model;
  TextEditingController _controller = TextEditingController();
  String _result = '';
  String _explanation = '';
  String _suggestion = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    final vocabJson = await rootBundle.loadString('assets/json/nb_model.json');
    final modelJson = await rootBundle.loadString('assets/json/vocab.json');
    setState(() {
      _vocab = Map<String, int>.from(json.decode(vocabJson));
      _model = json.decode(modelJson);
    });
  }

  List<int> _vectorizeMessage(String message) {
    List<int> counts = List.filled(_vocab!.length, 0);
    for (String word in message.toLowerCase().split(RegExp(r'\W+'))) {
      if (word.isNotEmpty && _vocab!.containsKey(word)) {
        counts[_vocab![word]!] += 1;
      }
    }
    return counts;
  }

  bool _predictSpam(String message) {
    if (_model == null || _vocab == null) return false;

    List<int> counts = _vectorizeMessage(message);
    List<double> scores = [];

    for (int c = 0; c < _model!['classes'].length; c++) {
      double score = _model!['class_log_prior'][c];
      for (int i = 0; i < counts.length; i++) {
        if (counts[i] > 0) {
          score += counts[i] * _model!['feature_log_prob'][c][i];
        }
      }
      scores.add(score);
    }

    int predictedClass = scores.indexOf(scores.reduce(max));
    return _model!['classes'][predictedClass] == 1; // 1 = spam
  }

  List<String> _detectSpamKeywords(String message) {
    List<String> spamIndicators = ['free', 'win', 'prize', 'claim', 'urgent', 'guaranteed', 'congratulations', 'offer', 'lottery', 'cash', 'click', 'link'];
    return spamIndicators.where((word) => message.toLowerCase().contains(word)).toList();
  }

  void _detectSpam() {
    if (_controller.text.isEmpty || _vocab == null || _model == null) return;

    setState(() { _isLoading = true; });

    bool isSpam = _predictSpam(_controller.text);
    List<String> keywords = _detectSpamKeywords(_controller.text);

    String keywordExplanation = keywords.isEmpty
        ? 'No obvious spam keywords detected.'
        : 'Contains common spam keywords: ${keywords.join(', ')}';

    setState(() {
      _result = isSpam ? 'Spam' : 'Not Spam';
      _explanation = isSpam
          ? 'Why Spam? Model probability indicates unsolicited/promotional content. $keywordExplanation'
          : 'Why Not Spam? Model indicates legitimate message. $keywordExplanation';
      _suggestion = isSpam
          ? 'Suggestion: Delete the message, block the sender, avoid clicking links, and report as spam.'
          : 'Suggestion: Safe to read. Reply only if you trust the sender.';
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SMS Spam Detector', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal[700],
        elevation: 4,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: 'Paste or type SMS message',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  maxLines: 5,
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _detectSpam,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal[500],
                padding: EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Analyze Message', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
            SizedBox(height: 30),
            if (_result.isNotEmpty)
              AnimatedContainer(
                duration: Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _result == 'Spam'
                        ? [Colors.redAccent[100]!, Colors.red[400]!]
                        : [Colors.green[100]!, Colors.green[400]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Result: $_result', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 12),
                    Text(_explanation, style: TextStyle(fontSize: 17, color: Colors.white)),
                    SizedBox(height: 12),
                    Text(_suggestion, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}