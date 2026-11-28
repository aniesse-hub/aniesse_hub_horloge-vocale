import 'package:flutter_tts/flutter_tts.dart';

import '../models/app_language.dart';

class SpeechService {
  final FlutterTts _engine = FlutterTts();

  Future<void> speakTime(DateTime time, AppLanguage language) async {
    await _engine.setLanguage(language.speechLocale);
    await _engine.setSpeechRate(0.47);
    await _engine.speak(_spokenTime(time, language));
  }

  Future<void> stop() => _engine.stop();

  String _spokenTime(DateTime time, AppLanguage language) {
    final hour = time.hour;
    final minute = time.minute;
    if (language == AppLanguage.french) {
      final hourLabel = hour == 1 ? 'heure' : 'heures';
      final minuteLabel = minute == 1 ? 'minute' : 'minutes';
      return minute == 0
          ? 'Il est $hour $hourLabel.'
          : 'Il est $hour $hourLabel $minute $minuteLabel.';
    }

    final period = hour < 12 ? 'AM' : 'PM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    if (minute == 0) {
      return 'It is $hour12 $period.';
    }
    final minuteText = minute < 10 ? 'oh $minute' : '$minute';
    return 'It is $hour12 $minuteText $period.';
  }
}
