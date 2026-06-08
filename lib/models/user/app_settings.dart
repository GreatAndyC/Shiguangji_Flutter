class AppSettings {
  bool isDarkMode;
  String language;
  bool notificationsEnabled;
  int breakfastStartHour;
  int lunchStartHour;
  int dinnerStartHour;
  bool isPro;
  DateTime? proExpiryDate;

  AppSettings({
    this.isDarkMode = false,
    this.language = 'zh',
    this.notificationsEnabled = true,
    this.breakfastStartHour = 7,
    this.lunchStartHour = 12,
    this.dinnerStartHour = 18,
    this.isPro = false,
    this.proExpiryDate,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? language,
    bool? notificationsEnabled,
    int? breakfastStartHour,
    int? lunchStartHour,
    int? dinnerStartHour,
    bool? isPro,
    DateTime? proExpiryDate,
    bool clearProExpiryDate = false,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      breakfastStartHour: breakfastStartHour ?? this.breakfastStartHour,
      lunchStartHour: lunchStartHour ?? this.lunchStartHour,
      dinnerStartHour: dinnerStartHour ?? this.dinnerStartHour,
      isPro: isPro ?? this.isPro,
      proExpiryDate:
          clearProExpiryDate ? null : proExpiryDate ?? this.proExpiryDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'language': language,
        'notificationsEnabled': notificationsEnabled,
        'breakfastStartHour': breakfastStartHour,
        'lunchStartHour': lunchStartHour,
        'dinnerStartHour': dinnerStartHour,
        'isPro': isPro,
        'proExpiryDate': proExpiryDate?.toIso8601String(),
      };

  factory AppSettings.fromJson(Map<dynamic, dynamic> json) => AppSettings(
        isDarkMode: json['isDarkMode'] as bool? ?? false,
        language: json['language'] as String? ?? 'zh',
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        breakfastStartHour: json['breakfastStartHour'] as int? ?? 7,
        lunchStartHour: json['lunchStartHour'] as int? ?? 12,
        dinnerStartHour: json['dinnerStartHour'] as int? ?? 18,
        isPro: json['isPro'] as bool? ?? false,
        proExpiryDate: json['proExpiryDate'] != null
            ? DateTime.parse(json['proExpiryDate'] as String)
            : null,
      );
}
