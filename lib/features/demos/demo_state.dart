enum DemoRunStatus {
  ready,
  permissionRequired,
  running,
  success,
  failure,
  unsupported,
}

class DemoState {
  const DemoState({required this.status, required this.message});

  final DemoRunStatus status;
  final String message;
}
