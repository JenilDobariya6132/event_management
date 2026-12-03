// test/models/budget_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/budget_model.dart';

void main() {
  group('BudgetItemModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'wedding_id': 10,
          'category_name': 'Venue',
          'estimated_amount': '500000',
          'actual_amount': '480000',
          'notes': 'Paid advance',
        };

    group('fromJson', () {
      test('parses complete budget item', () {
        final b = BudgetItemModel.fromJson(sampleJson());
        expect(b.id, 1);
        expect(b.weddingId, 10);
        expect(b.categoryName, 'Venue');
        expect(b.estimatedAmount, 500000.0);
        expect(b.actualAmount, 480000.0);
        expect(b.notes, 'Paid advance');
      });

      test('defaults categoryName to General when missing', () {
        final json = sampleJson()..remove('category_name');
        final b = BudgetItemModel.fromJson(json);
        expect(b.categoryName, 'General');
      });

      test('defaults estimatedAmount to 0.0 when null', () {
        final json = sampleJson()..['estimated_amount'] = null;
        final b = BudgetItemModel.fromJson(json);
        expect(b.estimatedAmount, 0.0);
      });

      test('defaults actualAmount to 0.0 when null', () {
        final json = sampleJson()..['actual_amount'] = null;
        final b = BudgetItemModel.fromJson(json);
        expect(b.actualAmount, 0.0);
      });

      test('parses double amounts', () {
        final json = sampleJson()
          ..['estimated_amount'] = '1250000.5'
          ..['actual_amount'] = '1000000.75';
        final b = BudgetItemModel.fromJson(json);
        expect(b.estimatedAmount, 1250000.5);
        expect(b.actualAmount, 1000000.75);
      });

      test('handles null notes', () {
        final json = sampleJson()..['notes'] = null;
        final b = BudgetItemModel.fromJson(json);
        expect(b.notes, isNull);
      });

      test('handles string ids', () {
        final json = sampleJson()
          ..['id'] = '2'
          ..['wedding_id'] = '5';
        final b = BudgetItemModel.fromJson(json);
        expect(b.id, 2);
        expect(b.weddingId, 5);
      });
    });

    group('budget variance calculation', () {
      test('under budget when actual < estimated', () {
        final b = BudgetItemModel(
          id: 1,
          weddingId: 1,
          categoryName: 'Catering',
          estimatedAmount: 200000.0,
          actualAmount: 180000.0,
        );
        final variance = b.estimatedAmount - b.actualAmount;
        expect(variance, 20000.0);
        expect(variance > 0, isTrue);
      });

      test('over budget when actual > estimated', () {
        final b = BudgetItemModel(
          id: 1,
          weddingId: 1,
          categoryName: 'Decoration',
          estimatedAmount: 100000.0,
          actualAmount: 120000.0,
        );
        final overspend = b.actualAmount - b.estimatedAmount;
        expect(overspend, 20000.0);
      });
    });
  });
}
