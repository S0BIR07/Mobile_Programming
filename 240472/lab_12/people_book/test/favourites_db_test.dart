import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _samplePerson(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Tester',
      email: '$first@example.com',
      phone: '555-1234',
      city: 'London',
      country: 'United Kingdom',
      postcode: 'SW1A 1AA',
      nat: 'GB',
      age: 30,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/p.jpg',
      birthday: DateTime.utc(1996, 1, 1),
      latitude: 51.5,
      longitude: -0.1,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all() returns newest first and duplicate add keeps count at 2', () async {
    final p1 = _samplePerson('u1', 'Alice');
    final p2 = _samplePerson('u2', 'Bob');

    await db.add(p1, savedAt: 1000);
    await db.add(p2, savedAt: 2000);
    await db.add(p1, savedAt: 1500);

    final list = await db.all();
    expect(await db.count(), 2);
    expect(list.first.uuid, 'u2');
    expect(list.last.uuid, 'u1');
  });

  test('remove deletes row and isFavourite becomes false', () async {
    final p1 = _samplePerson('u1', 'Alice');
    await db.add(p1);
    expect(await db.isFavourite('u1'), true);

    await db.remove('u1');
    expect(await db.isFavourite('u1'), false);
  });
}