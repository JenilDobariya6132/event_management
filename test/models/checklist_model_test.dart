// test/models/checklist_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/checklist_model.dart';

void main() {
  group('ChecklistTaskModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'wedding_id': 10,
          'task_title': 'Book the venue',
          'category': 'Venue',
          'due_date': '2026-09-01',
          'priority': 'high',
          'status': 'completed',
        };

    group('fromJson', () {
      test('parses complete checklist task', () {
        final t = ChecklistTaskModel.fromJson(sampleJson());
        expect(t.id, 1);
        expect(t.weddingId, 10);
        expect(t.taskTitle, 'Book the venue');
        expect(t.category, 'Venue');
        expect(t.dueDate, '2026-09-01');
        expect(t.priority, 'high');
        expect(t.status, 'completed');
        expect(t.isCompleted, isTrue);
      });

      test('pending status results in isCompleted = false', () {
        final json = sampleJson()..['status'] = 'pending';
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.isCompleted, isFalse);
      });

      test('defaults category to General when missing', () {
        final json = sampleJson()..remove('category');
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.category, 'General');
      });

      test('defaults priority to medium when missing', () {
        final json = sampleJson()..remove('priority');
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.priority, 'medium');
      });

      test('defaults status to pending when missing', () {
        final json = sampleJson()..remove('status');
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.status, 'pending');
        expect(t.isCompleted, isFalse);
      });

      test('handles null due_date', () {
        final json = sampleJson()..['due_date'] = null;
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.dueDate, isNull);
      });

      test('handles string ids', () {
        final json = sampleJson()
          ..['id'] = '99'
          ..['wedding_id'] = '25';
        final t = ChecklistTaskModel.fromJson(json);
        expect(t.id, 99);
        expect(t.weddingId, 25);
      });
    });

    group('isCompleted getter', () {
      test('returns true only when status is completed', () {
        final completed = ChecklistTaskModel(
          id: 1, weddingId: 1, taskTitle: 'Task',
          category: 'Cat', priority: 'high', status: 'completed',
        );
        expect(completed.isCompleted, isTrue);
      });

      test('returns false when status is pending', () {
        final pending = ChecklistTaskModel(
          id: 2, weddingId: 1, taskTitle: 'Task',
          category: 'Cat', priority: 'medium', status: 'pending',
        );
        expect(pending.isCompleted, isFalse);
      });
    });
  });
}
