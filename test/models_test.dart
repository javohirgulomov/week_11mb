import 'dart:convert';
import 'dart:io';
import 'package:api_catalog/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the saved fixture', () {
    final json =
        jsonDecode(File('test/fixtures/product.json').readAsStringSync())
            as Map<String, dynamic>;
    final p = Product.fromJson(json);
    expect(p.title, 'Essence Mascara Lash Princess');
    expect(p.price, isA<double>());
    expect(p.tags.length, 2);
    expect(p.reviews.length, 3);
  });

  test('missing brand and tags do not crash', () {
    final p = Product.fromJson({
      'id': 1,
      'title': 'Test',
      'description': 'd',
      'price': 10, // int on purpose
      'rating': 4,
      'thumbnail': 'x',
      'dimensions': {'width': 1, 'height': 2, 'depth': 3},
    });
    expect(p.brand, isNull);
    expect(p.tags, isEmpty); // decision: missing tags become an empty list
    expect(p.price, 10.0);
  });
}