enum AppLanguage {
  french,
  english;

  String get speechLocale => switch (this) {
    AppLanguage.french => 'fr-FR',
    AppLanguage.english => 'en-US',
  };
}
