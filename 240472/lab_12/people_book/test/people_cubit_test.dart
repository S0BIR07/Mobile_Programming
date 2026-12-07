import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  blocTest<PeopleCubit, PeopleState>(
    'load() emits PeopleLoading then PeopleLoaded',
    build: () {
      final fixture = File('test/fixtures/people.json').readAsBytesSync();
      final client = MockClient((_) async => http.Response.bytes(fixture, 200));
      return PeopleCubit(PeopleApi(client: client));
    },
    act: (cubit) => cubit.load(seed: 'lab12'),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>()
          .having((s) => s.people.length, 'people.length', 3)
          .having((s) => s.seed, 'seed', 'lab12'),
    ],
  );
}