import 'package:flutter_test/flutter_test.dart';
import 'package:ime_mongol_package/model/suggest_word.dart';

void main() {
  group('SuggestWord', () {
    test('constructor initializes properties correctly', () {
      final word = SuggestWord('test', 4, 100, 2);

      expect(word.str, equals('test'));
      expect(word.length, equals(4));
      expect(word.frequency, equals(100));
      expect(word.distance, equals(2));
      expect(word.score, equals(0)); // Default score
    });

    test('convert static method transforms list correctly', () {
      final suggestWords = [
        SuggestWord('word1', 5, 100, 1),
        SuggestWord('word2', 5, 200, 2),
        SuggestWord('word3', 5, 50, 0),
      ];

      final result = SuggestWord.convert(suggestWords);

      expect(result.length, equals(3));
      expect(result[0], equals('word1'));
      expect(result[1], equals('word2'));
      expect(result[2], equals('word3'));
    });

    test('convert handles empty list', () {
      final result = SuggestWord.convert([]);
      expect(result, isEmpty);
    });

    test('toString returns string representation', () {
      final word = SuggestWord('test', 4, 100, 2);
      final str = word.toString();

      expect(str, contains('test'));
      expect(str, contains('4'));
      expect(str, contains('100'));
      expect(str, contains('2'));
    });

    test('score can be modified', () {
      final word = SuggestWord('test', 4, 100, 2);
      expect(word.score, equals(0));

      word.score = 50;
      expect(word.score, equals(50));
    });
  });
}
