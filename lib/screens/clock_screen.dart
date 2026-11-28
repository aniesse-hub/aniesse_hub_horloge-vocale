import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_language.dart';
import '../services/preferences_service.dart';
import '../services/speech_service.dart';
import '../widgets/ad_banner.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key, this.showAds = true});

  final bool showAds;

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen>
    with WidgetsBindingObserver {
  final PreferencesService _preferences = PreferencesService();
  final SpeechService _speech = SpeechService();
  DateTime _now = DateTime.now();
  AppLanguage _language = AppLanguage.french;
  bool _hourlyAnnouncement = false;
  bool _isReady = false;
  bool _isSpeaking = false;
  String? _lastAnnouncedHour;
  Timer? _clockTimer;

  bool get _isFrench => _language == AppLanguage.french;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (!mounted) return;
      setState(() => _now = now);
      _announceOnTheHour(now);
    });
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final results = await Future.wait<Object>([
      _preferences.loadLanguage(),
      _preferences.loadHourlyAnnouncement(),
    ]);
    if (!mounted) return;
    setState(() {
      _language = results[0] as AppLanguage;
      _hourlyAnnouncement = results[1] as bool;
      _isReady = true;
    });
  }

  Future<void> _selectLanguage(AppLanguage language) async {
    setState(() => _language = language);
    await _preferences.saveLanguage(language);
  }

  Future<void> _setHourlyAnnouncement(bool enabled) async {
    setState(() => _hourlyAnnouncement = enabled);
    await _preferences.saveHourlyAnnouncement(enabled);
  }

  Future<void> _speakNow() async {
    setState(() => _isSpeaking = true);
    try {
      await _speech.speakTime(_now, _language);
    } on PlatformException {
      if (mounted) _showSpeechError();
    } finally {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  void _announceOnTheHour(DateTime now) {
    if (!_hourlyAnnouncement || now.minute != 0 || now.second != 0) return;
    final hourKey = '${now.year}-${now.month}-${now.day}-${now.hour}';
    if (_lastAnnouncedHour == hourKey) return;
    _lastAnnouncedHour = hourKey;
    unawaited(_speakNow());
  }

  void _showSpeechError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFrench
              ? 'Synthèse vocale indisponible. Vérifiez la voix installée sur votre appareil.'
              : 'Speech is unavailable. Check the voice installed on your device.',
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() => _now = DateTime.now());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    unawaited(_speech.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                children: [
                  _buildHeader(colors),
                  const SizedBox(height: 26),
                  _buildGreeting(theme, colors),
                  const SizedBox(height: 16),
                  _buildClockCard(colors),
                  const SizedBox(height: 18),
                  _buildAnnouncementCard(colors),
                  const SizedBox(height: 18),
                  _buildOfflineNote(colors),
                ],
              ),
            ),
            if (widget.showAds) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: AdBanner(
                  key: const ValueKey('ad-banner'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme colors) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.access_time_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'aniesse_hub',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        SegmentedButton<AppLanguage>(
          showSelectedIcon: false,
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
          ),
          segments: const [
            ButtonSegment(value: AppLanguage.french, label: Text('FR')),
            ButtonSegment(value: AppLanguage.english, label: Text('EN')),
          ],
          selected: {_language},
          onSelectionChanged: _isReady
              ? (selection) => _selectLanguage(selection.first)
              : null,
        ),
      ],
    );
  }

  Widget _buildGreeting(ThemeData theme, ColorScheme colors) {
    final greeting = _isFrench ? 'Votre temps, tout simplement' : 'Your time, simply';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          _isFrench
              ? 'Une horloge claire, avec la voix de votre choix.'
              : 'A clear clock, with the voice you choose.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildClockCard(ColorScheme colors) {
    final time = '${_twoDigits(_now.hour)}:${_twoDigits(_now.minute)}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF176D67), Color(0xFF278F80)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wb_sunny_outlined, size: 17, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                _formatDate(_now, _language),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 76,
                height: 1,
                fontWeight: FontWeight.w300,
                letterSpacing: -3,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: _isSpeaking ? null : _speakNow,
              icon: Icon(_isSpeaking ? Icons.graphic_eq : Icons.volume_up_rounded),
              label: Text(
                _isFrench ? 'Écouter l’heure' : 'Speak the time',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 10, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9ECE8)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(Icons.notifications_active_outlined, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isFrench ? 'Annonce chaque heure' : 'Hourly announcement',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  _isFrench ? 'Quand l’application est ouverte' : 'While the app is open',
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _hourlyAnnouncement,
            onChanged: _isReady ? _setHourlyAnnouncement : null,
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineNote(ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4F1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.wifi_off_rounded, size: 19, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isFrench
                  ? 'L’horloge fonctionne hors ligne. Les annonces vocales utilisent les voix installées sur votre téléphone.'
                  : 'The clock works offline. Voice announcements use voices installed on your phone.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static String _formatDate(DateTime date, AppLanguage language) {
    const frenchDays = [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ];
    const frenchMonths = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    const englishDays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const englishMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (language == AppLanguage.french) {
      return '${frenchDays[date.weekday - 1]} ${date.day} ${frenchMonths[date.month - 1]}';
    }
    return '${englishDays[date.weekday - 1]}, ${englishMonths[date.month - 1]} ${date.day}';
  }
}
