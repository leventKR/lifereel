import 'package:shared_preferences/shared_preferences.dart';

const onboardingSeenKey = 'onboarding_seen';
const softTeaserSeenKey = 'soft_teaser_seen';

Future<bool> isOnboardingSeen() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(onboardingSeenKey) ?? false;
}

Future<void> markOnboardingSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(onboardingSeenKey, true);
}

Future<bool> isSoftTeaserSeen() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(softTeaserSeenKey) ?? false;
}

Future<void> markSoftTeaserSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(softTeaserSeenKey, true);
}
