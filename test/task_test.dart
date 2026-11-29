import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prak2_aplikasi_catatan/services/firestore_service.dart';

void main() {
  test('data Firestore diubah menjadi tugas termasuk timestamp dan default', () {
    final date = DateTime.utc(2026, 1, 2);
    final task = Task.fromDoc('abc', {'title': 'Kuliah', 'isDone': true, 'timestamp': Timestamp.fromDate(date)});
    expect(task.id, 'abc');
    expect(task.title, 'Kuliah');
    expect(task.isDone, isTrue);
    expect(task.timestamp?.millisecondsSinceEpoch, date.millisecondsSinceEpoch);
    final pending = Task.fromDoc('pending', {});
    expect(pending.title, '');
    expect(pending.isDone, isFalse);
    expect(pending.timestamp, isNull);
  });
}

