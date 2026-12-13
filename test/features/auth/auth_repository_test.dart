import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/auth/data/auth_repository_impl.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fake_storage.dart';

const _loginAnswer = {
  'token': 'mock-jwt-token-123',
  'user': {'name': 'Iphone Store', 'email': 'merchant@parallax.lk'},
};

void main() {
  late FakeSecureStorage storage;

  setUp(() => storage = FakeSecureStorage());

  group('AuthRepositoryImpl.login', () {
    test('posts the email and password to /auth/login', () async {
      final f = fakeDio((_) => (200, _loginAnswer));

      await AuthRepositoryImpl(f.dio, storage).login(
        email: 'merchant@parallax.lk',
        password: '123456',
        rememberMe: false,
      );

      final request = f.adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/auth/login');
      expect(request.data,
          {'email': 'merchant@parallax.lk', 'password': '123456'});
    });

    test('returns the session from the answer', () async {
      final f = fakeDio((_) => (200, _loginAnswer));

      final session = await AuthRepositoryImpl(f.dio, storage).login(
        email: 'merchant@parallax.lk',
        password: '123456',
        rememberMe: false,
      );

      expect(session.token, 'mock-jwt-token-123');
      expect(session.name, 'Iphone Store');
      expect(session.email, 'merchant@parallax.lk');
    });

    test('saves the token only when Remember Me is on', () async {
      final f = fakeDio((_) => (200, _loginAnswer));
      final repo = AuthRepositoryImpl(f.dio, storage);

      await repo.login(email: 'a@b.co', password: '123456', rememberMe: false);
      expect(storage.data['auth_token'], isNull);

      await repo.login(email: 'a@b.co', password: '123456', rememberMe: true);
      expect(storage.data['auth_token'], 'mock-jwt-token-123');
    });

    test('a failed login becomes an AppException', () async {
      final f = fakeDio((_) => (401, {'message': 'Invalid email or password'}));

      await expectLater(
        AuthRepositoryImpl(f.dio, storage)
            .login(email: 'a@b.co', password: 'wrong1', rememberMe: true),
        throwsA(isA<AppException>()),
      );
      expect(storage.data, isEmpty); // nothing saved
    });

    test('an answer without a user becomes an AppException', () async {
      final f = fakeDio((_) => (200, {'token': 'abc'}));

      await expectLater(
        AuthRepositoryImpl(f.dio, storage)
            .login(email: 'a@b.co', password: '123456', rememberMe: false),
        throwsA(isA<AppException>().having(
            (e) => e.message, 'message', 'Unexpected response from server.')),
      );
    });
  });

  group('AuthRepositoryImpl token', () {
    test('savedToken returns the stored token, logout removes it', () async {
      final f = fakeDio((_) => (200, {}));
      final repo = AuthRepositoryImpl(f.dio, storage);
      storage.data['auth_token'] = 'abc';

      expect(await repo.savedToken(), 'abc');

      await repo.logout();

      expect(await repo.savedToken(), isNull);
    });
  });
}
