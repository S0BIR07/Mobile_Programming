import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('PeoplePage.fromJson parses test/fixtures/people.json cleanly', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final page = PeoplePage.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    expect(page.people.length, 3);
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
  });

  test('Person.fromJson handles integer postcode and null id.value', () {
    final map = <String, dynamic>{
      'name': {'first': 'Ada', 'last': 'Lovelace'},
      'location': {
        'city': 'London',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '51.5074', 'longitude': '-0.1278'},
      },
      'email': 'ada@example.com',
      'login': {'uuid': 'uuid-123'},
      'dob': {'date': '1990-12-10T00:00:00.000Z', 'age': 35},
      'phone': '555-0100',
      'id': {'name': 'NIN', 'value': null},
      'picture': {
        'large': 'https://example.com/large.jpg',
        'thumbnail': 'https://example.com/thumb.jpg',
      },
      'nat': 'GB',
    };

    final person = Person.fromJson(map);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 51.5074);
    expect(person.longitude, -0.1278);
  });
}