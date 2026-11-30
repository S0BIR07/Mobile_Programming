import 'dart:convert';
import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';

void main() {
  blocTest<SearchBloc, SearchState>(
    'emits [SearchLoading, SearchResults] when query returns products',
    build: () {
      final fixture = jsonDecode(File('test/fixtures/product.json').readAsStringSync());
      final client = MockClient((_) async => http.Response(
            jsonEncode({'products': [fixture], 'total': 1, 'skip': 0, 'limit': 20}),
            200,
          ));
      return SearchBloc(ProductApi(client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits [SearchIdle] when submitted query is empty',
    build: () {
      final client = MockClient((_) async => http.Response('{}', 200));
      return SearchBloc(ProductApi(client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('')),
    expect: () => [
      isA<SearchIdle>(),
    ],
  );
}