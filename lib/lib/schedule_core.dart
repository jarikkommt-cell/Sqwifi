import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    final base = GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme);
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
      textTheme: base.copyWith(
        headlineMedium: base.headlineMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleMedium: base.titleMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: base.bodyMedium?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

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
  String get formattedStart => _fmt(startMinutes);
  String get formattedEnd => _fmt(endMinutes);

  static String _fmt(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  BellTime copyWith({int? startMinutes, int? endMinutes}) => BellTime(
        lessonNumber: lessonNumber,
        startMinutes: startMinutes ?? this.startMinutes,
        endMinutes: endMinutes ?? this.endMinutes,
      );

  Map<String, dynamic> toJson() => {
        'number': lessonNumber,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
      };

  factory BellTime.fromJson(Map<String, dynamic> j) => BellTime(
        lessonNumber: j['number'] as int,
        startMinutes: j['startMinutes'] as int,
        endMinutes: j['endMinutes'] as int,
      );

  static String encodeList(List<BellTime> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<BellTime> decodeList(String raw) => (jsonDecode(raw) as List)
      .map((e) => BellTime.fromJson(e as Map<String, dynamic>))
      .toList();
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

class ScheduleData {
  static const String className = '11-Б';

  static const Map<int, List<Lesson>> weekSchedule = {
    DateTime.monday:
