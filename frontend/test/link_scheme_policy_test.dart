import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/services/link_scheme_policy.dart';

void main() {
  test('only http, https and mailto links may be opened', () {
    expect(isAllowedExternalLink('https://github.com/x'), isTrue);
    expect(isAllowedExternalLink('HTTP://example.com'), isTrue);
    expect(isAllowedExternalLink('mailto:me@example.com'), isTrue);
    expect(isAllowedExternalLink('javascript:alert(1)'), isFalse);
    expect(isAllowedExternalLink(' JavaScript:alert(1)'), isFalse);
    expect(isAllowedExternalLink('data:text/html,hi'), isFalse);
    expect(isAllowedExternalLink('/relative/path'), isFalse);
    expect(isAllowedExternalLink(''), isFalse);
  });
}
