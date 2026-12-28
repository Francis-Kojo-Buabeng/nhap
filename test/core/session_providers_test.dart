import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

import '../support/fakes.dart';

ProviderContainer _container(
  FakeAuthRepository auth, {
  FakeFacilityRepository? facilities,
}) => ProviderContainer.test(
  retry: (count, error) => null,
  overrides: [
    authRepositoryProvider.overrideWithValue(auth),
    connectionRepositoryProvider.overrideWithValue(FakeConnectionRepository()),
    facilityRepositoryProvider.overrideWithValue(
      facilities ?? FakeFacilityRepository(),
    ),
  ],
);

void main() {
  test('signs in as a guest when nobody is signed in', () async {
    final auth = FakeAuthRepository();
    final container = _container(auth)
      ..listen(currentUidProvider, (_, _) {})
      ..listen(guestSignInProvider, (_, _) {});
    await pumpEventQueue();
    expect(auth.guestSignIns, 1);
    expect(container.read(currentUidProvider), 'guest');
  });

  test('never replaces an account', () async {
    final auth = FakeAuthRepository(
      user: const AuthUser(uid: 'patient', isGuest: false),
    );
    final container = _container(auth)
      ..listen(currentUidProvider, (_, _) {})
      ..listen(guestSignInProvider, (_, _) {});
    await pumpEventQueue();
    expect(auth.guestSignIns, 0);
    expect(container.read(currentUidProvider), 'patient');
  });

  test('a failed sign-in is quiet, and can be tried again', () async {
    final auth = FakeAuthRepository(isOnline: false);
    final container = _container(auth)
      ..listen(currentUidProvider, (_, _) {})
      ..listen(guestSignInProvider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(guestSignInProvider).hasError, isFalse);
    auth.isOnline = true;
    container.invalidate(guestSignInProvider);
    await pumpEventQueue();
    expect(container.read(currentUidProvider), 'guest');
  });

  test('asks for facilities again after the first sign-in', () async {
    final facilities = FakeFacilityRepository();
    final auth = FakeAuthRepository();
    final container = _container(auth, facilities: facilities)
      ..listen(facilitiesProvider, (_, _) {});
    await pumpEventQueue();
    expect(facilities.refreshes, 1);
    await auth.signInAsGuest();
    await pumpEventQueue();
    expect(facilities.refreshes, 2);
    // A guest who gets an account does not cause another read.
    auth.become(const AuthUser(uid: 'guest', isGuest: false));
    await pumpEventQueue();
    expect(facilities.refreshes, 2);
    container.dispose();
  });
}
