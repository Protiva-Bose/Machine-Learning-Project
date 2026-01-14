import 'package:flutter/cupertino.dart';
import '../../bangla_spam_detect_screen.dart';
import '../../core/constant/route_names.dart';
import '../../home_screen.dart';
import '../../spam_detect.dart';
import '../../spam_msg_detect.dart';

class AppRoutes {
  static const String initialRoute = RouteNames.spamCategoryScreen;

  static final Map<String, WidgetBuilder> routes = {
    RouteNames.spamCategoryScreen: (context) => const SpamCategoryScreen(),
    RouteNames.englishEmailSpamDetectorApp: (context) => const SpamDetectorScreen(),
    RouteNames.banglaEmailSpamDetectorApp: (context) => const BanglaEmailSpamDetectorApp(),
    RouteNames.englishMsgSpamDetectorApp: (context) => const EnglishMsgSpamDetectorApp(),
  };
}