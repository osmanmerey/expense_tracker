class ForgotPasswordResult {
  final String message;

  /// Present in Development/Testing API responses for local reset without email.
  final String? resetToken;

  const ForgotPasswordResult({
    required this.message,
    this.resetToken,
  });
}
