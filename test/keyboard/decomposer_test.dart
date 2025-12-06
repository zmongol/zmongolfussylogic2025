import 'package:flutter_test/flutter_test.dart';
import 'package:ime_mongol_package/keyboard/decomposer.dart';

void main() {
  group('Decomposer', () {
    late Decomposer decomposer;

    setUp(() {
      decomposer = Decomposer();
    });

    test('decomposes simple latin input', () {
      final result = decomposer.decompose('test');

      expect(result, isNotEmpty);
      expect(result, isA<List<List<String>>>());
    });

    test('returns empty for empty input', () {
      final result = decomposer.decompose('');

      expect(result, isEmpty);
    });

    test('handles single character', () {
      final result = decomposer.decompose('a');

      expect(result, isNotEmpty);
      expect(result.first, isNotEmpty);
    });

    test('decomposes multiple characters correctly', () {
      final result = decomposer.decompose('hello');

      expect(result, isNotEmpty);
      for (final sequence in result) {
        expect(sequence, isNotEmpty);
        expect(sequence.length, greaterThanOrEqualTo(1));
      }
    });

    test('consistent results for same input', () {
      final input = 'mongol';
      final result1 = decomposer.decompose(input);
      final result2 = decomposer.decompose(input);

      expect(result1.length, equals(result2.length));
    });
  });
}
