import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/deep_links.dart';

void main() {
  test('allows links to a Pokemon', () {
    expect(isAllowedDeepLink('/pokedex/pokemon/25'), isTrue);
  });

  test('ignores anything else', () {
    expect(isAllowedDeepLink('/sign-in'), isFalse);
    expect(isAllowedDeepLink('/pokedex/pokemon/abc'), isFalse);
    expect(isAllowedDeepLink('/pokedex/pokemon/25/../../settings'), isFalse);
    expect(isAllowedDeepLink('https://example.com'), isFalse);
  });
}
