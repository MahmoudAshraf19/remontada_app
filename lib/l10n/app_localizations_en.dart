// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'REMONTADA';

  @override
  String get appTagline => 'Discover & book football pitches near you';

  @override
  String get splashTitle => 'Remontada';

  @override
  String get splashTagline => 'The match isn\'t over yet';

  @override
  String get welcomeHeadline => 'Play Your Next Match';

  @override
  String get welcomeSubtitle =>
      'Enterprise-grade foundation for pitch discovery, instant bookings, and match organization.';

  @override
  String get themeSectionTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get designSystemShowcase => 'Design System';

  @override
  String get typographyShowcase => 'Typography Hierarchy';

  @override
  String get buttonsShowcase => 'Action Buttons';

  @override
  String get primaryAction => 'Book a Pitch';

  @override
  String get secondaryAction => 'Find Teammates';

  @override
  String get outlinedAction => 'Explore Facilities';

  @override
  String get searchPitchesHint => 'Search pitches, districts, or clubs...';

  @override
  String get samplePitchTitle => 'Camp Nou Arena 5v5';

  @override
  String get samplePitchLocation => 'New Cairo • Floodlit Turf';

  @override
  String samplePitchPrice(String price) {
    return '$price / hr';
  }

  @override
  String get statusReady => 'Foundation Ready';

  @override
  String get retry => 'Retry';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get emptyStateTitle => 'Nothing here yet';

  @override
  String get notFoundTitle => 'Page Not Found';

  @override
  String get notFoundMessage => 'The requested route could not be found.';

  @override
  String get goHome => 'Back to Home';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';
}
