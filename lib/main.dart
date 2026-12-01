import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WidgetSyncService.initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const Schedule11BApp());
}

class Schedule11BApp extends StatelessWidget {
  const Schedule11BApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розклад 11-Б',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkGold,
      home: const HomeScreen(),
    );
  }
}

// ==================== ТЕМА ТА КОЛЬОРИ ====================

class AppColors {
  static const Color background = Color(0xFF09090C);
  static const Color surface = Color(0xFF121218);
  static const Color surfaceElevated = Color(0xFF1A1A22);
  static const Color borderSubtle = Color(0xFF262632);

  static const Color goldPrimary = Color(0xFFD4AF37);
  static const Color goldBright = Color(0xFFF3D574);
  static const Color goldMuted = Color(0xFF9A7D28);
  static const Color goldGlow = Color(0x28D4AF37);

  static const Color textPrimary = Color(0xFFF6F4EE);
  static const Color textSecondary = Color(0xFFA09C92);
  static const Color textMuted = Color(0xFF68655E);
}

class AppTheme {
  static ThemeData get darkGold {
    final baseTextTheme =
        GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.goldPrimary,
        secondary: AppColors.goldBright,
        surface: AppColors.surface,
        onPrimary: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ==================== МОДЕЛІ ====================

class Lesson {
  final int number;
  final String subject;

  const Lesson({required this.number, required this.subject});
}

class BellTime {
  final int lessonNumber;
  final int startMinutes;
  final int endMinutes;

  const BellTime({
    required this.lessonNumber,
    required this.startMinutes,
    required this.endMinutes,
  });

  String get formattedRange => '$formattedStart – $formattedEnd';
  String get formattedStart => _format(startMinutes);
  String get formattedEnd => _format(endMinutes);

  static String _format(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  BellTime copyWith({int? startMinutes, int? endMinutes}) {
    return BellTime(
      lessonNumber: lessonNumber,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'number': lessonNumber,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
      };

  factory BellTime.fromJson(Map<String, dynamic> json) => BellTime(
        lessonNumber: json['number'] as int,
        startMinutes: json['startMinutes'] as int,
        endMinutes: json['endMinutes'] as int,
      );

  static String encodeList(List<BellTime> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<BellTime> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => BellTime.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

enum LessonStatus { completed, current, next, upcoming, neutral }

class DayScheduleEvaluation {
  final int? currentLessonNumber;
  final int? nextLessonNumber;
  final String statusBanner;
  final double? currentProgress;

  const DayScheduleEvaluation({
    this.currentLessonNumber,
    this.nextLessonNumber,
    required this.statusBanner,
    this.currentProgress,
  });
}

// ==================== РОЗКЛАД 11-Б ====================

class ScheduleData {
  static const String className = '11-Б';

  static const Map<int, List<Lesson>> weekSchedule = {
    DateTime.monday: [
      Lesson(number: 1, subject: 'Фізика'),
      Lesson(number: 2, subject: 'Хімія'),
      Lesson(number: 3, subject: 'Українська мова'),
      Lesson(number: 4, subject: 'Українська література'),
      Lesson(number: 5, subject: 'Інформатика'),
      Lesson(number: 6, subject: 'Англійська мова'),
    ],
    DateTime.tuesday: [
      Lesson(number: 1, subject: 'Алгебра'),
      Lesson(number: 2, subject: 'Фізика'),
      Lesson(number: 3, subject: 'Захист України'),
      Lesson(number: 4, subject: 'Історія України'),
      Lesson(number: 5, subject: 'Українська мова'),
      Lesson(number: 6, subject: 'Мистецтво'),
    ],
    DateTime.wednesday: [
      Lesson(number: 1, subject: 'Українська мова'),
      Lesson(number: 2, subject: 'Українська література'),
      Lesson(number: 3, subject: 'Біологія'),
      Lesson(number: 4, subject: 'Фізкультура'),
      Lesson(number: 5, subject: 'Англійська мова'),
      Lesson(number: 6, subject: 'Захист України'),
      Lesson(number: 7, subject: 'Мистецтво / Інформатика'),
    ],
    DateTime.thursday: [
      Lesson(number: 1, subject: 'Хімія'),
      Lesson(number: 2, subject: 'Українська мова'),
      Lesson(number: 3, subject: 'Фізика'),
      Lesson(number: 4, subject: 'Алгебра'),
      Lesson(number: 5, subject: 'Геометрія'),
      Lesson(number: 6, subject: 'Фізкультура'),
    ],
    DateTime.friday: [
      Lesson(number: 1, subject: 'Всесвітня історія'),
      Lesson(number: 2, subject: 'Біологія'),
      Lesson(number: 3, subject: 'Алгебра'),
      Lesson(number: 4, subject: 'Географія'),
      Lesson(number: 5, subject: 'Зарубіжна література'),
      Lesson(number: 6, subject: 'Астрономія'),
      Lesson(number: 7, subject: 'Фізкультура'),
    ],
  };

  static const List<BellTime> defaultBellTimes = [
    BellTime(lessonNumber: 1, startMinutes: 8 * 60 + 30, endMinutes: 9 * 60 + 15),
    BellTime(lessonNumber: 2, startMinutes: 9 * 60 + 25, endMinutes: 10 * 60 + 10),
    BellTime(lessonNumber: 3, startMinutes: 10 * 60 + 30, endMinutes: 11 * 60 + 15),
    BellTime(lessonNumber: 4, startMinutes: 11 * 60 + 35, endMinutes: 12 * 60 + 20),
    BellTime(lessonNumber: 5, startMinutes: 12 * 60 + 30, endMinutes: 13 * 60 + 15),
    BellTime(lessonNumber: 6, startMinutes: 13 * 60 + 25, endMinutes: 14 * 60 + 10),
    BellTime(lessonNumber: 7, startMinutes: 14 * 60 + 20, endMinutes: 15 * 60 + 5),
  ];

  static const Map<int, String> dayNames = {
    DateTime.monday: 'Понеділок',
    DateTime.tuesday: 'Вівторок',
    DateTime.wednesday: 'Середа',
    DateTime.thursday: 'Четвер',
    DateTime.friday: "П'ятниця",
    DateTime.saturday: 'Субота',
    DateTime.sunday: 'Неділя',
  };

  static const Map<int, String> shortDayNames = {
    DateTime.monday: 'Пн',
    DateTime.tuesday: 'Вт',
    DateTime.wednesday: 'Ср',
    DateTime.thursday: 'Чт',
    DateTime.friday: 'Пт',
  };

  static const List<String> _monthsGenitive = [
    'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
    'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня',
  ];

  static String formatUkrainianDate(DateTime date) {
    final dayName = dayNames[date.weekday] ?? '';
    final monthName = _monthsGenitive[date.month - 1];
    return '$dayName, ${date.day} $monthName';
  }
}

// ==================== СЕРВІСИ ====================

class ScheduleService {
  static DayScheduleEvaluation evaluateDay({
    required List<Lesson> lessons,
    required List<BellTime> bellTimes,
    required bool bellTimesEnabled,
    required bool isToday,
    required DateTime now,
  }) {
    if (!bellTimesEnabled) {
      return const DayScheduleEvaluation(statusBanner: 'Час уроків не задано');
    }

    if (!isToday) {
      return DayScheduleEvaluation(statusBanner: 'Всього уроків: ${lessons.length}');
    }

    final nowMinutes = now.hour * 60 + now.minute;
    final bellMap = {for (final b in bellTimes) b.lessonNumber: b};

    for (final lesson in lessons) {
      final bell = bellMap[lesson.number];
      if (bell == null) continue;
      if (nowMinutes >= bell.startMinutes && nowMinutes < bell.endMinutes) {
        final duration = (bell.endMinutes - bell.startMinutes).clamp(1, 300);
        final elapsed = nowMinutes - bell.startMinutes;
        final remaining = bell.endMinutes - nowMinutes;
        return DayScheduleEvaluation(
          currentLessonNumber: lesson.number,
          statusBanner: 'Зараз ${lesson.number}-й урок • ще $remaining хв',
          currentProgress: (elapsed / duration).clamp(0.0, 1.0),
        );
      }
    }

    for (final lesson in lessons) {
      final bell = bellMap[lesson.number];
      if (bell == null) continue;
      if (nowMinutes < bell.startMinutes) {
        final untilStart = bell.startMinutes - nowMinutes;
        final prefix = lesson.number == lessons.first.number
            ? 'До початку уроків'
            : 'Перерва';
        return DayScheduleEvaluation(
          nextLessonNumber: lesson.number,
          statusBanner:
              '$prefix • ${lesson.subject} через ${_formatDuration(untilStart)}',
        );
      }
    }

    return const DayScheduleEvaluation(
      statusBanner: 'Уроки на сьогодні завершено',
    );
  }

  static LessonStatus statusForLesson({
    required int lessonNumber,
    required DayScheduleEvaluation evaluation,
    required List<BellTime> bellTimes,
    required bool bellTimesEnabled,
    required bool isToday,
    required DateTime now,
  }) {
    if (!bellTimesEnabled || !isToday) return LessonStatus.neutral;
    if (evaluation.currentLessonNumber == lessonNumber) return LessonStatus.current;
    if (evaluation.nextLessonNumber == lessonNumber) return LessonStatus.next;

    BellTime? bell;
    for (final b in bellTimes) {
      if (b.lessonNumber == lessonNumber) {
        bell = b;
        break;
      }
    }
    if (bell == null) return LessonStatus.neutral;

    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes >= bell.endMinutes
        ? LessonStatus.completed
        : LessonStatus.upcoming;
  }

  static String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes хв';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h год' : '$h год $m хв';
  }
}

class WidgetSyncService {
  static const String _prefBellEnabled = 'bell_times_enabled';
  static const String _prefBellJson = 'bell_times_json';
  static const String iOSAppGroupId = 'group.com.school.schedule11b';
  static const String iOSWidgetName = 'ScheduleWidget';
  static const String androidWidgetName = 'ScheduleWidgetProvider';

  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(iOSAppGroupId);
  }

  static Future<({bool enabled, List<BellTime> bellTimes})> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prefBellEnabled) ?? true;
    final rawJson = prefs.getString(_prefBellJson);

    List<BellTime> bellTimes = ScheduleData.defaultBellTimes;
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        bellTimes = BellTime.decodeList(rawJson);
      } catch (_) {
        bellTimes = ScheduleData.defaultBellTimes;
      }
    }
    return (enabled: enabled, bellTimes: bellTimes);
  }

  static Future<void> saveAndSync({
    required bool bellTimesEnabled,
    required List<BellTime> bellTimes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = BellTime.encodeList(bellTimes);

    await prefs.setBool(_prefBellEnabled, bellTimesEnabled);
    await prefs.setString(_prefBellJson, encoded);

    await HomeWidget.saveWidgetData<bool>(_prefBellEnabled, bellTimesEnabled);
    await HomeWidget.saveWidgetData<String>(_prefBellJson, encoded);

    await HomeWidget.updateWidget(
      iOSName: iOSWidgetName,
      androidName: androidWidgetName,
    );
  }
}

// ==================== ГОЛОВНИЙ ЕКРАН ====================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late DateTime _now;
  int? _selectedWeekday;
  bool _bellTimesEnabled = true;
  List<BellTime> _bellTimes = ScheduleData.defaultBellTimes;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _now = DateTime.now();
    _resetToToday();
    _loadSettings();

    _ticker = Timer.periodic(const Duration(seconds: 15), (_) {
      final fresh = DateTime.now();
      if (!mounted) return;
      final dayChanged = fresh.day != _now.day || fresh.month != _now.month;
      setState(() {
        _now = fresh;
        if (dayChanged) _resetToToday();
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final fresh = DateTime.now();
      final dayChanged = fresh.day != _now.day || fresh.month != _now.month;
      setState(() {
        _now = fresh;
        if (dayChanged) _resetToToday();
      });
      WidgetSyncService.saveAndSync(
        bellTimesEnabled: _bellTimesEnabled,
        bellTimes: _bellTimes,
      );
    }
  }

  void _resetToToday() {
    final isWeekend =
        _now.weekday == DateTime.saturday || _now.weekday == DateTime.sunday;
    _selectedWeekday = isWeekend ? null : _now.weekday;
  }

  Future<void> _loadSettings() async {
    final settings = await WidgetSyncService.loadSettings();
    if (!mounted) return;
    setState(() {
      _bellTimesEnabled = settings.enabled;
      _bellTimes = settings.bellTimes;
    });
    await WidgetSyncService.saveAndSync(
      bellTimesEnabled: _bellTimesEnabled,
      bellTimes: _bellTimes,
    );
  }

  Future<void> _openBellSettings() async {
    final result =
        await showModalBottomSheet<({bool enabled, List<BellTime> bellTimes})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BellScheduleSheet(
        initialEnabled: _bellTimesEnabled,
        initialBellTimes: _bellTimes,
      ),
    );
    if (result == null) return;
    setState(() {
      _bellTimesEnabled = result.enabled;
      _bellTimes = result.bellTimes;
    });
    await WidgetSyncService.saveAndSync(
      bellTimesEnabled: _bellTimesEnabled,
      bellTimes: _bellTimes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTodayWeekend =
        _now.weekday == DateTime.saturday || _now.weekday == DateTime.sunday;
    final showWeekendScreen = _selectedWeekday == null;
    final viewingIsToday = showWeekendScreen || _selectedWeekday == _now.weekday;

    final lessons = _selectedWeekday != null
        ? (ScheduleData.weekSchedule[_selectedWeekday!] ?? const <Lesson>[])
        : const <Lesson>[];

    final bellMap = {for (final b in _bellTimes) b.lessonNumber: b};
    final evaluation = showWeekendScreen
        ? null
        : ScheduleService.evaluateDay(
            lessons: lessons,
            bellTimes: _bellTimes,
            bellTimesEnabled: _bellTimesEnabled,
            isToday: viewingIsToday,
            now: _now,
          );

    final headerDayTitle = showWeekendScreen
        ? (ScheduleData.dayNames[_now.weekday] ?? 'Вихідний')
        : (ScheduleData.dayNames[_selectedWeekday!] ?? '');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.goldBright, AppColors.goldPrimary],
                      ),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      ScheduleData.className,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.background,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ScheduleData.formatUkrainianDate(_now),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (!viewingIsToday || (isTodayWeekend && !showWeekendScreen))
                    TextButton(
                      onPressed: () => setState(_resetToToday),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.goldBright,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text(
                        'Сьогодні',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  IconButton(
                    onPressed: _openBellSettings,
                    tooltip: 'Час уроків',
                    icon: Icon(
                      Icons.schedule_rounded,
                      color: _bellTimesEnabled
                          ? AppColors.goldBright
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                headerDayTitle,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 30),
              ),
              if (evaluation != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: evaluation.currentLessonNumber != null
                            ? AppColors.goldBright
                            : evaluation.nextLessonNumber != null
                                ? AppColors.goldPrimary
                          
