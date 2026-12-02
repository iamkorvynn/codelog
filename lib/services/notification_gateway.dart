/// Abstraction over local notification scheduling for testability.
abstract interface class NotificationGateway {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  });

  Future<void> cancel(int id);
}

/// In-memory notification gateway used in unit and widget tests.
class FakeNotificationGateway implements NotificationGateway {
  bool initialized = false;
  bool permissionGranted = true;
  final Map<int, ({String title, String body, int hour, int minute})>
      scheduled = <int, ({String title, String body, int hour, int minute})>{};
  int cancelCalls = 0;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    scheduled[id] = (title: title, body: body, hour: hour, minute: minute);
  }

  @override
  Future<void> cancel(int id) async {
    cancelCalls++;
    scheduled.remove(id);
  }
}
