import 'dart:io';
import 'package:api_catalog/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  test('getProducts returns one product', () async {
    final client = MockClient((_) async => http.Response(
        '{"products":[$fixture],"total":1,"skip":0,"limit":20}', 200));
    final page = await ProductApi(client: client).getProducts();
    expect(page.products.length, 1);
  });

  test('404 throws ApiException', () async {
    final client = MockClient(
        (_) async => http.Response('{"message":"not found"}', 404));
    expect(() => ProductApi(client: client).getProduct(0),
        throwsA(isA<ApiException>()));
  });
}