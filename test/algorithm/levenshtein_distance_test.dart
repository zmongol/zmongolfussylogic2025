import 'package:flutter_test/flutter_test.dart';
import 'package:ime_mongol_package/algorithm/levenshtein_distance.dart';

void main() {
  group('Levenshtein Distance', () {
    test('identical strings should have distance 0', () {
      expect(getLevenshteinDistance('hello', 'hello'), equals(0));
      expect(getLevenshteinDistance('test', 'test'), equals(0));
      expect(getLevenshteinDistance('', ''), equals(0));
    });

    test('one empty string should return length of other string', () {
      expect(getLevenshteinDistance('', 'hello'), equals(5));
      expect(getLevenshteinDistance('hello', ''), equals(5));
      expect(getLevenshteinDistance('test', ''), equals(4));
    });

    test('single character difference', () {
      expect(getLevenshteinDistance('hello', 'hallo'), equals(1));
      expect(getLevenshteinDistance('cat', 'bat'), equals(1));
      expect(getLevenshteinDistance('test', 'text'), equals(1));
    });

    test('insertion operation', () {
      expect(getLevenshteinDistance('cat', 'cats'), equals(1));
      expect(getLevenshteinDistance('test', 'tests'), equals(1));
    });

    test('deletion operation', () {
      expect(getLevenshteinDistance('cats', 'cat'), equals(1));
      expect(getLevenshteinDistance('hello', 'hell'), equals(1));
    });

    test('multiple operations', () {
      expect(getLevenshteinDistance('kitten', 'sitting'), equals(3));
      expect(getLevenshteinDistance('saturday', 'sunday'), equals(3));
    });

    test('completely different strings', () {
      expect(getLevenshteinDistance('abc', 'xyz'), equals(3));
      expect(getLevenshteinDistance('hello', 'world'), equals(4));
    });
  });
}
