import 'package:flutter_test/flutter_test.dart';
import 'package:ime_mongol_package/algorithm/jaro_winkler_distance.dart';

void main() {
  group('Jaro-Winkler Distance', () {
    late JaroWinklerDistance jwd;

    setUp(() {
      jwd = JaroWinklerDistance();
    });

    test('identical strings should have maximum similarity', () {
      expect(jwd.getDistance('hello', 'hello'), greaterThan(0.9));
      expect(jwd.getDistance('test', 'test'), greaterThan(0.9));
    });

    test('completely different strings should have low similarity', () {
      expect(jwd.getDistance('abc', 'xyz'), lessThan(0.5));
      expect(jwd.getDistance('hello', 'world'), lessThan(0.7));
    });

    test('similar strings should have high similarity', () {
      expect(jwd.getDistance('martha', 'marhta'), greaterThan(0.8));
      expect(jwd.getDistance('dixon', 'dickson'), greaterThan(0.7));
    });

    test('strings with common prefix should have higher similarity', () {
      final score1 = jwd.getDistance('hello', 'hella');
      final score2 = jwd.getDistance('ahello', 'bhello');

      // Common prefix increases similarity
      expect(score1, greaterThan(score2));
    });

    test('empty strings', () {
      expect(jwd.getDistance('', ''), equals(0.0));
      expect(jwd.getDistance('hello', ''), equals(0.0));
      expect(jwd.getDistance('', 'world'), equals(0.0));
    });

    test('case sensitivity', () {
      final score1 = jwd.getDistance('Hello', 'hello');
      final score2 = jwd.getDistance('hello', 'hello');

      // Should be different due to case
      expect(score1, lessThan(score2));
    });
  });
}
