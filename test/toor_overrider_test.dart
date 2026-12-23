import 'package:test/expect.dart';
import 'package:test/scaffolding.dart';
import 'package:toor/toor.dart';
import 'package:toor/toor_test.dart';

void main() {
  group('Override', () {
    test('overrides factories', () {
      const initialObject = 1984;
      const overridenObject = 451;

      final testFactory = Toor.instance.registerFactory<int>(
        () => initialObject,
      );

      expect(testFactory(), initialObject);
      testFactory.override(() => overridenObject);
      expect(testFactory(), overridenObject);
    });

    test('overrides lazy singletons', () {
      final initialObject = 12;
      final overridenObject = 23;

      final lazySingleton = Toor.instance.registerLazySingleton(
        () => initialObject,
      );

      expect(lazySingleton(), initialObject);
      lazySingleton.override(() => overridenObject);
      expect(lazySingleton(), overridenObject);
    });

    group('mutable lazy singletons', () {
      test('overrides one with a default value', () {
        final mutableSingleton = Toor.instance.registerMutableLazySingleton(
          create: () => 'default',
        );
        expect(mutableSingleton(), 'default');

        mutableSingleton.override(() => 'overridden');
        expect(mutableSingleton(), 'overridden');
      });

      test('overrides one without a default value', () {
        final mutableSingleton =
            Toor.instance.registerMutableLazySingleton<int>();

        mutableSingleton.override(() => 451);
        expect(mutableSingleton(), 451);
      });

      test('creates the overridden object lazily and once', () {
        final mutableSingleton =
            Toor.instance.registerMutableLazySingleton<Object>();
        var createCount = 0;

        mutableSingleton.override(() {
          createCount++;
          return Object();
        });
        expect(createCount, 0);

        expect(mutableSingleton(), same(mutableSingleton()));
        expect(createCount, 1);
      });

      test('replaces a value that was put, and can be changed with put', () {
        final mutableSingleton =
            Toor.instance.registerMutableLazySingleton<int>();
        mutableSingleton.put(1);

        mutableSingleton.override(() => 2);
        expect(mutableSingleton(), 2);

        mutableSingleton.put(3);
        expect(mutableSingleton(), 3);
      });

      test('keeps the override after a reset, like lazy singletons do', () {
        final lazySingleton = Toor.instance.registerLazySingleton(() => 1);
        final mutableSingleton = Toor.instance.registerMutableLazySingleton(
          create: () => 1,
        );
        lazySingleton.override(() => 2);
        mutableSingleton.override(() => 2);
        mutableSingleton.put(3);

        lazySingleton.reset();
        mutableSingleton.reset();

        expect(lazySingleton(), 2);
        expect(mutableSingleton(), 2);
      });
    });
  });
}
