import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:spam_detect_ml/core/constant/route_names.dart';

class SpamCategoryScreen extends StatelessWidget {
  const SpamCategoryScreen({super.key});

  static const List<List<Color>> cardGradients = [
    [Color(0xFF0D47A1), Color(0xFF1976D2)],
    [Color(0xFF1565C0), Color(0xFF42A5F5)],
    [Color(0xFF1E88E5), Color(0xFF64B5F6)],
    [Color(0xFF2196F3), Color(0xFF81D4FA)],
    [Color(0xFF03A9F4), Color(0xFF80DEEA)],
    [Color(0xFF00BCD4), Color(0xFFB2EBF2)],
  ];

  static const List<IconData> cardIcons = [
    Icons.email_outlined,
    Icons.mark_email_read_outlined,
    Icons.sms_outlined,
    Icons.chat_bubble_outline,
    Icons.phishing,
    Icons.smart_toy_outlined,
  ];

  static const List<String> cardTitles = [
    "English Email Spam",
    "Bangla Email Spam",
    "English SMS Spam",
    "Bangla SMS Spam",
    "Phishing Messages",
    "AI Generated Spam",
  ];

  static const String routeEnglishEmail = RouteNames.englishEmailSpamDetectorApp;
  static const String routeBanglaEmail = RouteNames.banglaEmailSpamDetectorApp;
  static const String routeEnglishSMS = RouteNames.englishMsgSpamDetectorApp;
  static const String routeBanglaSMS = RouteNames.englishMsgSpamDetectorApp;
  static const String routePhishing = RouteNames.englishMsgSpamDetectorApp;
  static const String routeAIGenerated = RouteNames.englishMsgSpamDetectorApp;

  Widget _spamCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        debugPrint("Tapped: $title");
        onTap();
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: gradientColors[1].withOpacity(0.6),
                blurRadius: 20,
                offset: const Offset(0, 10),
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.white30,
                            blurRadius: 15,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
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
          centerTitle: true,
          title: const Text(
            "Spam Categories",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF001F3F), Color(0xFF0A2C5A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 1.0,
              physics: const BouncingScrollPhysics(),
              children: [

                _spamCard(
                  context: context,
                  title: cardTitles[0],
                  icon: cardIcons[0],
                  gradientColors: cardGradients[0],
                  onTap: () => Navigator.pushNamed(context, routeEnglishEmail),
                ),

                _spamCard(
                  context: context,
                  title: cardTitles[1],
                  icon: cardIcons[1],
                  gradientColors: cardGradients[1],
                  onTap: () => Navigator.pushNamed(context, routeBanglaEmail),
                ),

                _spamCard(
                  context: context,
                  title: cardTitles[2],
                  icon: cardIcons[2],
                  gradientColors: cardGradients[2],
                  onTap: () => Navigator.pushNamed(context, routeEnglishSMS),
                ),

                _spamCard(
                  context: context,
                  title: cardTitles[3],
                  icon: cardIcons[3],
                  gradientColors: cardGradients[3],
                  onTap: () => Navigator.pushNamed(context, routeBanglaSMS),
                ),

                _spamCard(
                  context: context,
                  title: cardTitles[4],
                  icon: cardIcons[4],
                  gradientColors: cardGradients[4],
                  onTap: () => Navigator.pushNamed(context, routePhishing),
                ),

                _spamCard(
                  context: context,
                  title: cardTitles[5],
                  icon: cardIcons[5],
                  gradientColors: cardGradients[5],
                  onTap: () => Navigator.pushNamed(context, routeAIGenerated),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}