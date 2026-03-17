class RegexStrings {
  RegexStrings._();

  static final RegExp emailRegex = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
  static final RegExp phoneRegex = RegExp(r'^\d{10}$');
  static final RegExp otpRegex = RegExp(r'^\d{6}$');
}
