import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/profile_repository.dart';
import '../repositories/health_repository.dart';
import '../repositories/water_repository.dart';
import '../repositories/sleep_repository.dart';
import '../repositories/activity_repository.dart';
import '../repositories/medication_repository.dart';
import '../repositories/symptom_repository.dart';
import '../repositories/mood_repository.dart';
import '../repositories/goal_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  return HealthRepository();
});

final waterRepositoryProvider = Provider<WaterRepository>((ref) {
  return WaterRepository();
});

final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  return SleepRepository();
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository();
});

final medicationRepositoryProvider = Provider<MedicationRepository>((ref) {
  return MedicationRepository();
});

final symptomRepositoryProvider = Provider<SymptomRepository>((ref) {
  return SymptomRepository();
});

final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  return MoodRepository();
});

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});
