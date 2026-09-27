import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yazio/state/gamification_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GamificationProvider Tests', () {
    late GamificationProvider gamificationProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      gamificationProvider = GamificationProvider();
      await gamificationProvider.init();
    });

    test('initial points, level, and default badges', () {
      expect(gamificationProvider.points, greaterThanOrEqualTo(0));
      expect(gamificationProvider.currentLevel.levelNumber, equals(1));
      expect(gamificationProvider.currentLevel.title, equals('Einsteiger'));
      expect(gamificationProvider.unlockedBadgeIds.contains('b_first_log'), isTrue);
    });

    test('addPoints increases points and levels up correctly', () async {
      final initialPoints = gamificationProvider.points;
      await gamificationProvider.addPoints(50);
      expect(gamificationProvider.points, equals(initialPoints + 50));

      await gamificationProvider.addPoints(200);
      expect(gamificationProvider.currentLevel.levelNumber, equals(3));
      expect(gamificationProvider.currentLevel.title, equals('Gesundheits-Freund'));
    });

    test('unlockBadge adds new badge to unlocked set', () async {
      expect(gamificationProvider.unlockedBadgeIds.contains('b_step_pioneer'), isFalse);

      await gamificationProvider.unlockBadge('b_step_pioneer');
      expect(gamificationProvider.unlockedBadgeIds.contains('b_step_pioneer'), isTrue);
    });

    test('updateStreak updates streak days and triggers streak badge', () {
      gamificationProvider.updateStreak(5, true);
      expect(gamificationProvider.streakDays, equals(5));
      expect(gamificationProvider.isStreakActiveToday, isTrue);
      expect(gamificationProvider.unlockedBadgeIds.contains('b_streak_hero'), isTrue);
    });
  });
}
