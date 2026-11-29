import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/domain/photo_rules.dart';

const a = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/a.jpg';
const b = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/b.jpg';
const c = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/c.jpg';

void main() {
  group('addresses', () {
    test('only secure Cloudinary addresses are valid', () {
      expect(PhotoRules.isValidUrl(a), isTrue);
      expect(PhotoRules.isValidUrl('http://res.cloudinary.com/demo/a.jpg'), isFalse);
      expect(PhotoRules.isValidUrl('https://evil.example.com/a.jpg'), isFalse);
      expect(PhotoRules.isValidUrl(''), isFalse);
      expect(PhotoRules.isValidUrl('https://res.cloudinary.com/demo/a b.jpg'), isFalse);
    });

    test('clean keeps valid, different addresses and at most 4', () {
      final cleaned = PhotoRules.clean([
        a,
        'https://evil.example.com/x.jpg',
        a,
        42,
        b,
        c,
        'https://res.cloudinary.com/demo/d.jpg',
        'https://res.cloudinary.com/demo/e.jpg',
      ]);
      expect(cleaned.length, 4);
      expect(cleaned.take(3), [a, b, c]);
    });
  });

  group('the list of photos', () {
    test('can add only while there is room', () {
      expect(PhotoRules.canAdd(3), isTrue);
      expect(PhotoRules.canAdd(PhotoRules.maxPhotos), isFalse);
    });

    test('adds to the end and ignores a duplicate', () {
      expect(PhotoRules.add([a], b), [a, b]);
      expect(PhotoRules.add([a, b], b), [a, b]);
    });

    test('removes one photo', () {
      expect(PhotoRules.remove([a, b, c], b), [a, c]);
    });

    test('makes a photo the main one by moving it to the front', () {
      expect(PhotoRules.makeMain([a, b, c], c), [c, a, b]);
      expect(PhotoRules.makeMain([a, b], 'missing'), [a, b]);
    });
  });

  group('optimize', () {
    test('adds a size and quality setting to the address', () {
      expect(PhotoRules.optimize(a),
          'https://res.cloudinary.com/demo/image/upload/w_900,c_limit,q_auto,f_auto/v1/queueless/places/a.jpg');
      expect(PhotoRules.optimize(a, width: 200).contains('w_200'), isTrue);
    });

    test('does not change other addresses or add it twice', () {
      const other = 'https://example.com/a.jpg';
      expect(PhotoRules.optimize(other), other);
      final once = PhotoRules.optimize(a);
      expect(PhotoRules.optimize(once), once);
    });
  });
}