/// Arguments for [AppRoutes.resetPassword].
class ResetPasswordArgs {
  final String email;
  final String? token;

  const ResetPasswordArgs({
    required this.email,
    this.token,
  });
}
