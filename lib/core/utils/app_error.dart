class AppError implements Exception {
  AppError(this.message, {this.type = AppErrorType.unknown});
  final String message;
  final AppErrorType type;

  @override
  String toString() => message;
}

enum AppErrorType { unknown, network, authentication, empty, validation }
