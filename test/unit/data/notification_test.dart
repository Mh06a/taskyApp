import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/datasources/local/notification_local_data_source_impl.dart';

void main() {
  group('Notification ID (FNV-1a)', () {
    test('matches known FNV-1a values and is stable', () {
      expect(NotificationLocalDataSourceImpl.notificationIdFor(''), 18652613);
      expect(
        NotificationLocalDataSourceImpl.notificationIdFor('a'),
        1678518572,
      );
      expect(
        NotificationLocalDataSourceImpl.notificationIdFor('task_abc_123'),
        1964267768,
      );
    });

    test('fits in 31 bits', () {
      final id = NotificationLocalDataSourceImpl.notificationIdFor(
        'f47ac10b-58cc-4372-a567-0e02b2c3d479',
      );
      expect(id, inInclusiveRange(0, 0x7FFFFFFF));
    });
  });
}
