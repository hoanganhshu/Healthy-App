class AppearancePreferences {
  const AppearancePreferences({
    this.weekStarts = 'Monday',
    this.analyticsSharing = true,
  });

  final String weekStarts;
  final bool analyticsSharing;

  AppearancePreferences copyWith({
    String? weekStarts,
    bool? analyticsSharing,
  }) => AppearancePreferences(
    weekStarts: weekStarts ?? this.weekStarts,
    analyticsSharing: analyticsSharing ?? this.analyticsSharing,
  );
}
