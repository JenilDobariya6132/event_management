// test/providers/checklist_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/providers/checklist_provider.dart';
import 'package:event/models/checklist_model.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('ChecklistProvider', () {
    late ChecklistProvider provider;

    setUp(() {
      provider = ChecklistProvider();
    });

    group('initial state', () {
      test('tasks list starts empty', () {
        expect(provider.tasks, isEmpty);
      });

      test('completedTasksCount starts at 0', () {
        expect(provider.completedTasksCount, 0);
      });

      test('totalTasksCount starts at 0', () {
        expect(provider.totalTasksCount, 0);
      });

      test('isLoading starts false', () {
        expect(provider.isLoading, isFalse);
      });

      test('completionPercentage is 0.0 initially', () {
        expect(provider.completionPercentage, 0.0);
      });
    });

    group('fetchChecklist (demo fallback)', () {
      test('fetchChecklist populates tasks with demo data when API unavailable', () async {
        await provider.fetchChecklist();
        expect(provider.tasks, isNotEmpty);
        expect(provider.isLoading, isFalse);
      });

      test('demo checklist has 5 tasks', () async {
        await provider.fetchChecklist();
        expect(provider.tasks.length, 5);
      });

      test('tasks are ChecklistTaskModel instances', () async {
        await provider.fetchChecklist();
        for (final t in provider.tasks) {
          expect(t, isA<ChecklistTaskModel>());
        }
      });

      test('totalTasksCount matches tasks.length', () async {
        await provider.fetchChecklist();
        expect(provider.totalTasksCount, provider.tasks.length);
      });

      test('completedTasksCount matches actual completed tasks', () async {
        await provider.fetchChecklist();
        final count = provider.tasks.where((t) => t.isCompleted).length;
        expect(provider.completedTasksCount, count);
      });

      test('completionPercentage is between 0.0 and 1.0', () async {
        await provider.fetchChecklist();
        expect(provider.completionPercentage, greaterThanOrEqualTo(0.0));
        expect(provider.completionPercentage, lessThanOrEqualTo(1.0));
      });

      test('demo tasks have non-empty taskTitle', () async {
        await provider.fetchChecklist();
        for (final t in provider.tasks) {
          expect(t.taskTitle, isNotEmpty);
        }
      });

      test('demo tasks have valid priority values', () async {
        await provider.fetchChecklist();
        const validPriorities = {'low', 'medium', 'high'};
        for (final t in provider.tasks) {
          expect(validPriorities.contains(t.priority), isTrue,
              reason: '"${t.priority}" is not a valid priority');
        }
      });

      test('demo tasks have valid status values', () async {
        await provider.fetchChecklist();
        const validStatuses = {'pending', 'completed'};
        for (final t in provider.tasks) {
          expect(validStatuses.contains(t.status), isTrue,
              reason: '"${t.status}" is not a valid status');
        }
      });

      test('completionPercentage formula is correct', () async {
        await provider.fetchChecklist();
        if (provider.totalTasksCount > 0) {
          final expected = provider.completedTasksCount / provider.totalTasksCount;
          expect(provider.completionPercentage, closeTo(expected, 0.0001));
        }
      });
    });
  });
}
