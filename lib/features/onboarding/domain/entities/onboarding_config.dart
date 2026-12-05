/// Bilingual text with English fallback for unsupported languages.
class LocalizedText {
  const LocalizedText({
    required this.ar,
    required this.en,
  });

  factory LocalizedText.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LocalizedText(ar: '', en: '');
    return LocalizedText(
      ar: (json['ar'] as String?) ?? '',
      en: (json['en'] as String?) ?? '',
    );
  }

  final String ar;
  final String en;

  String resolve(String languageCode) {
    if (languageCode.toLowerCase() == 'ar') {
      return ar.isNotEmpty ? ar : en;
    }
    return en.isNotEmpty ? en : ar;
  }

  Map<String, dynamic> toJson() => {'ar': ar, 'en': en};
}

class OnboardingVisual {
  const OnboardingVisual({
    required this.type,
    required this.icon,
    this.url,
  });

  factory OnboardingVisual.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OnboardingVisual(type: 'icon', icon: 'stadium');
    }
    return OnboardingVisual(
      type: (json['type'] as String?) ?? 'icon',
      icon: (json['icon'] as String?) ?? 'stadium',
      url: json['url'] as String?,
    );
  }

  final String type;
  final String icon;
  final String? url;

  Map<String, dynamic> toJson() => {
        'type': type,
        'icon': icon,
        'url': url,
      };
}

class OnboardingNavigationConfig {
  const OnboardingNavigationConfig({
    required this.showSkip,
    required this.showPrevious,
    required this.showProgress,
    required this.nextLabel,
    required this.skipLabel,
    required this.finalLabel,
  });

  factory OnboardingNavigationConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OnboardingNavigationConfig(
        showSkip: true,
        showPrevious: true,
        showProgress: true,
        nextLabel: LocalizedText(ar: 'التالي', en: 'Next'),
        skipLabel: LocalizedText(ar: 'تخطي', en: 'Skip'),
        finalLabel: LocalizedText(ar: 'ابدأ الآن', en: 'Get Started'),
      );
    }
    return OnboardingNavigationConfig(
      showSkip: json['showSkip'] as bool? ?? true,
      showPrevious: json['showPrevious'] as bool? ?? true,
      showProgress: json['showProgress'] as bool? ?? true,
      nextLabel: LocalizedText.fromJson(
        json['nextLabel'] as Map<String, dynamic>?,
      ),
      skipLabel: LocalizedText.fromJson(
        json['skipLabel'] as Map<String, dynamic>?,
      ),
      finalLabel: LocalizedText.fromJson(
        json['finalLabel'] as Map<String, dynamic>?,
      ),
    );
  }

  final bool showSkip;
  final bool showPrevious;
  final bool showProgress;
  final LocalizedText nextLabel;
  final LocalizedText skipLabel;
  final LocalizedText finalLabel;

  Map<String, dynamic> toJson() => {
        'showSkip': showSkip,
        'showPrevious': showPrevious,
        'showProgress': showProgress,
        'nextLabel': nextLabel.toJson(),
        'skipLabel': skipLabel.toJson(),
        'finalLabel': finalLabel.toJson(),
      };
}

class OnboardingCtaConfig {
  const OnboardingCtaConfig({
    required this.enabled,
    required this.label,
    required this.destination,
  });

  factory OnboardingCtaConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OnboardingCtaConfig(
        enabled: false,
        label: LocalizedText(ar: '', en: ''),
        destination: 'home',
      );
    }
    return OnboardingCtaConfig(
      enabled: json['enabled'] as bool? ?? false,
      label: LocalizedText.fromJson(json['label'] as Map<String, dynamic>?),
      destination: (json['destination'] as String?) ?? 'home',
    );
  }

  final bool enabled;
  final LocalizedText label;
  final String destination;

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'label': label.toJson(),
        'destination': destination,
      };
}

class OnboardingScreenEntity {
  const OnboardingScreenEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.visual,
    required this.navigation,
    required this.cta,
    required this.order,
  });

  factory OnboardingScreenEntity.fromJson(Map<String, dynamic> json) {
    return OnboardingScreenEntity(
      id: (json['id'] as String?) ?? '',
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>?,
      ),
      visual: OnboardingVisual.fromJson(json['visual'] as Map<String, dynamic>?),
      navigation: OnboardingNavigationConfig.fromJson(
        json['navigation'] as Map<String, dynamic>?,
      ),
      cta: OnboardingCtaConfig.fromJson(json['cta'] as Map<String, dynamic>?),
      order: (json['order'] as num?)?.toInt() ?? 1,
    );
  }

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final OnboardingVisual visual;
  final OnboardingNavigationConfig navigation;
  final OnboardingCtaConfig cta;
  final int order;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title.toJson(),
        'description': description.toJson(),
        'visual': visual.toJson(),
        'navigation': navigation.toJson(),
        'cta': cta.toJson(),
        'order': order,
      };
}

class OnboardingConfig {
  const OnboardingConfig({
    required this.isEnabled,
    required this.currentVersion,
    required this.skipAllowed,
    required this.showProgress,
    required this.versionPolicy,
    required this.screens,
  });

  factory OnboardingConfig.fromJson(Map<String, dynamic> json) {
    final rawScreens = json['publishedSnapshot'] as List<dynamic>? ??
        json['screens'] as List<dynamic>? ??
        const [];
    final screens = rawScreens
        .whereType<Map<String, dynamic>>()
        .map(OnboardingScreenEntity.fromJson)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return OnboardingConfig(
      isEnabled: json['isEnabled'] as bool? ?? true,
      currentVersion: (json['currentVersion'] as num?)?.toInt() ?? 0,
      skipAllowed: json['skipAllowed'] as bool? ?? true,
      showProgress: json['showProgress'] as bool? ?? true,
      versionPolicy: (json['versionPolicy'] as String?) ?? 'new_version',
      screens: screens,
    );
  }

  final bool isEnabled;
  final int currentVersion;
  final bool skipAllowed;
  final bool showProgress;
  final String versionPolicy;
  final List<OnboardingScreenEntity> screens;

  Map<String, dynamic> toJson() => {
        'isEnabled': isEnabled,
        'currentVersion': currentVersion,
        'skipAllowed': skipAllowed,
        'showProgress': showProgress,
        'versionPolicy': versionPolicy,
        'screens': screens.map((s) => s.toJson()).toList(),
      };
}
