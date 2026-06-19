import 'package:flutter_test/flutter_test.dart';
import 'package:web_server_project/core/validation/contact_validator.dart';

void main() {
  group('ContactValidator', () {
    test('detects direct email addresses in application messages', () {
      expect(
        ContactValidator.containsDirectContact('검토 후 abc@test.com 으로 연락주세요.'),
        isTrue,
      );
    });

    test('detects mobile phone numbers with or without hyphens', () {
      expect(
        ContactValidator.containsDirectContact('연락처는 010-1234-5678 입니다.'),
        isTrue,
      );
      expect(
        ContactValidator.containsDirectContact('연락처는 01012345678 입니다.'),
        isTrue,
      );
    });

    test('does not detect unrelated numeric text as phone numbers', () {
      expect(
        ContactValidator.containsDirectContact('예상 일정은 2026-12-31까지입니다.'),
        isFalse,
      );
      expect(
        ContactValidator.containsDirectContact('프로젝트 번호는 010-123-4567입니다.'),
        isFalse,
      );
    });
  });
}
