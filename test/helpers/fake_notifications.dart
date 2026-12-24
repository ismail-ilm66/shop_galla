import 'package:shop_galla/core/notifications/notification_service.dart';

/// Records alert plans and permission asks instead of calling the plugin.
class FakeNotifications extends NotificationService {
  final plans = <List<PlannedAlert>>[];
  int asked = 0;

  @override
  Future<bool> requestPermission() async {
    asked++;
    return true;
  }

  @override
  Future<void> replaceAll(List<PlannedAlert> alerts) async => plans.add(alerts);
}
