class ContactValidator {
  const ContactValidator._();

  static final _email = RegExp(
    r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
    caseSensitive: false,
  );

  static final _phone = RegExp(
    r'(?:^|[^\d])010(?:-\d{4}-\d{4}|\d{8})(?:$|[^\d])',
  );

  static bool containsDirectContact(String value) {
    return _email.hasMatch(value) || _phone.hasMatch(value);
  }

  static String? applicationMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '지원 내용을 입력해주세요.';
    }
    if (containsDirectContact(value)) {
      return '이메일 또는 전화번호가 포함된 지원서는 제출할 수 없습니다.';
    }
    return null;
  }
}
