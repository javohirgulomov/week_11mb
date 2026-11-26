import 'dart:io';
import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  blocTest<ProductsCubit, ProductsState>(
    'success',
    build: () => ProductsCubit(ProductApi(
        client: MockClient((_) async => http.Response(
            '{"products":[$fixture],"total":1,"skip":0,"limit":20}', 200)))),
    act: (c) => c.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'failure',
    build: () => ProductsCubit(ProductApi(
        client: MockClient((_) async => http.Response('error', 500)))),
    act: (c) => c.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );
}