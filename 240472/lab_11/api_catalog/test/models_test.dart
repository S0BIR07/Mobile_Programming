import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:api_catalog/models/product.dart';

void main() {
  test('parses product fixture accurately', () {
    final raw = File('test/fixtures/product.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final product = Product.fromJson(json);

    expect(product.title, 'Essence Mascara Lash Princess');
    expect(product.price, isA<double>());
    expect(product.price, 9.99);
    expect(product.tags.length, 2);
    expect(product.reviews.length, 3);
  });

  test('handles missing brand and missing tags gracefully', () {
    final map = <String, dynamic>{
      'id': 10,
      'title': 'Test Item',
      'price': 10, // integer in JSON, should parse to double 10.0
      'rating': 4.5,
      'thumbnail': 'https://example.com/img.png',
      'dimensions': {'width': 1, 'height': 2, 'depth': 3},
      // brand and tags are omitted
    };

    final product = Product.fromJson(map);
    expect(product.brand, isNull);
    expect(product.tags, isEmpty);
    expect(product.price, 10.0);
  });
}