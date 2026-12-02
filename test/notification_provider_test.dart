import 'package:flutter_test/flutter_test.dart';
import 'package:healthcareappointment/pages/notification_model.dart';
import 'package:healthcareappointment/pages/notification_provider.dart';

void main() {
  test('adding a fictional notice updates state and notifies listeners', () {
    final provider = NotificationProvider();
    addTearDown(provider.dispose);
    var updates = 0;
    provider.addListener(() => updates++);
    final notice = NotificationModel(
      title: 'Demo appointment',
      message: 'Fictional test reminder',
      timestamp: DateTime.utc(2024, 12, 1),
    );

    provider.addNotification(notice);

    expect(provider.notifications, [notice]);
    expect(updates, 1);
  });
}
