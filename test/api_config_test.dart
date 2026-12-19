import 'package:book_store/services/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('API configuration accepts an HTTPS endpoint and normalizes its path',
      () {
    expect(
        ApiConfig.apiUriFor(' https://example.test/bookhive/api/ ').toString(),
        'https://example.test/bookhive/api');
  });

  test('missing, unsafe and legacy API endpoints are rejected', () {
    for (final value in [
      '',
      'http://example.test/api',
      'https://16.171.11.8/api',
      'https://example.test',
      'https://example.test/api?override=true',
      'https://user@example.test/api',
    ]) {
      expect(ApiConfig.apiUriFor(value), isNull, reason: value);
    }
  });

  test('existing bundled and secure external covers are supported', () {
    expect(ApiConfig.coverUrl('assets/images/Macbeth.jpg'),
        'assets/images/Macbeth.jpg');
    expect(ApiConfig.coverUrl('https://images.example.test/cover.jpg'),
        'https://images.example.test/cover.jpg');
    expect(ApiConfig.coverUrl('http://images.example.test/cover.jpg'), isEmpty);
    expect(ApiConfig.coverUrl('file:///tmp/cover.jpg'), isEmpty);
  });
}
