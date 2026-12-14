import 'package:fakahani/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('privacy policy URL is the canonical Fakahani page', () {
    expect(
      AppConfig.privacyPolicyUrl,
      'https://husseinmohamed99.github.io/privacy/fakahani/',
    );
  });
}
