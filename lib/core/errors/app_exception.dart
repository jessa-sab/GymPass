/// An error with a message that is safe to show to the user.
/// Services throw it; pages show [message] in a SnackBar or error card.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}
