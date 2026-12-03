// test/providers/budget_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/providers/budget_provider.dart';
import 'package:event/models/budget_model.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('BudgetProvider', () {
    late BudgetProvider provider;

    setUp(() {
      provider = BudgetProvider();
    });

    group('initial state', () {
      test('totalBudget starts at 500000.0', () {
        expect(provider.totalBudget, 500000.0);
      });

      test('totalEstimated starts at 0.0', () {
        expect(provider.totalEstimated, 0.0);
      });

      test('totalActual starts at 0.0', () {
        expect(provider.totalActual, 0.0);
      });

      test('items list starts empty', () {
        expect(provider.items, isEmpty);
      });

      test('isLoading starts false', () {
        expect(provider.isLoading, isFalse);
      });
    });

    group('fetchBudget (demo fallback)', () {
      test('fetchBudget populates items with demo data when API unavailable', () async {
        await provider.fetchBudget();
        expect(provider.items, isNotEmpty);
        expect(provider.isLoading, isFalse);
      });

      test('demo budget has 5 items', () async {
        await provider.fetchBudget();
        expect(provider.items.length, 5);
      });

      test('demo items have positive estimatedAmount', () async {
        await provider.fetchBudget();
        for (final item in provider.items) {
          expect(item.estimatedAmount, greaterThan(0));
        }
      });

      test('demo items have positive actualAmount', () async {
        await provider.fetchBudget();
        for (final item in provider.items) {
          expect(item.actualAmount, greaterThan(0));
        }
      });

      test('totalBudget is set to 2500000 in demo mode', () async {
        await provider.fetchBudget();
        expect(provider.totalBudget, 2500000.0);
      });

      test('totalEstimated is sum of all estimated amounts', () async {
        await provider.fetchBudget();
        final sum = provider.items.fold(0.0, (s, i) => s + i.estimatedAmount);
        expect(provider.totalEstimated, closeTo(sum, 0.01));
      });

      test('totalActual is sum of all actual amounts', () async {
        await provider.fetchBudget();
        final sum = provider.items.fold(0.0, (s, i) => s + i.actualAmount);
        expect(provider.totalActual, closeTo(sum, 0.01));
      });

      test('remainingBudget = totalBudget - totalActual', () async {
        await provider.fetchBudget();
        final expected = provider.totalBudget - provider.totalActual;
        expect(provider.remainingBudget, closeTo(expected, 0.01));
      });

      test('items contain BudgetItemModel instances', () async {
        await provider.fetchBudget();
        for (final item in provider.items) {
          expect(item, isA<BudgetItemModel>());
        }
      });
    });
  });
}
