import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ledgerly/data/services/google_auth_service.dart';
import 'package:mocktail/mocktail.dart';

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockAuthorizationClient extends Mock
    implements GoogleSignInAuthorizationClient {}

class MockAccount extends Mock implements GoogleSignInAccount {}

const _driveAppData = ['https://www.googleapis.com/auth/drive.appdata'];

void main() {
  late MockGoogleSignIn signIn;
  // The client from GoogleSignIn.authorizationClient, which names no account.
  late MockAuthorizationClient anyAccountClient;
  // The client from the account authenticate() returned.
  late MockAuthorizationClient accountClient;
  late MockAccount account;
  late GoogleAuthService service;

  setUp(() {
    // A fresh GoogleSignIn per test: initialize() is tracked per object.
    signIn = MockGoogleSignIn();
    anyAccountClient = MockAuthorizationClient();
    accountClient = MockAuthorizationClient();
    account = MockAccount();
    when(() => signIn.initialize(serverClientId: any(named: 'serverClientId')))
        .thenAnswer((_) async {});
    when(() => signIn.authorizationClient).thenReturn(anyAccountClient);
    when(() => signIn.authenticate(scopeHint: any(named: 'scopeHint')))
        .thenAnswer((_) async => account);
    when(() => signIn.signOut()).thenAnswer((_) async {});
    when(() => account.email).thenReturn('a@example.com');
    when(() => account.authorizationClient).thenReturn(accountClient);
    when(() => accountClient.authorizeScopes(any())).thenAnswer(
      (_) async => const GoogleSignInClientAuthorization(accessToken: 'tok'),
    );
    when(() => anyAccountClient.authorizationForScopes(any())).thenAnswer(
      (_) async => const GoogleSignInClientAuthorization(accessToken: 'tok'),
    );
    when(
      () => anyAccountClient.clearAuthorizationToken(
        accessToken: any(named: 'accessToken'),
      ),
    ).thenAnswer((_) async {});
    service = GoogleAuthService(signIn);
  });

  test('two services on one GoogleSignIn initialize it once, on first use, '
      'with the Web client ID as the server client ID', () async {
    final other = GoogleAuthService(signIn);
    verifyNever(
      () => signIn.initialize(serverClientId: any(named: 'serverClientId')),
    );

    await service.accessToken();
    await other.connect();
    await other.clearToken('tok');
    await service.signOut();

    verify(
      () => signIn.initialize(
        // The ledgerly-app-backup project's Web OAuth client (spec P1).
        serverClientId:
            '842052677498-9bmshpe5m0ltlgdki05qk1pp2pqege6q'
            '.apps.googleusercontent.com',
      ),
    ).called(1);
  });

  test('every call waits for initialize to finish', () async {
    final initialized = Completer<void>();
    when(() => signIn.initialize(serverClientId: any(named: 'serverClientId')))
        .thenAnswer((_) => initialized.future);

    final calls = [
      service.connect(),
      service.accessToken(),
      service.clearToken('tok'),
      service.signOut(),
    ];
    await pumpEventQueue();

    verify(
      () => signIn.initialize(serverClientId: any(named: 'serverClientId')),
    ).called(1);
    verifyNoMoreInteractions(signIn);
    verifyZeroInteractions(anyAccountClient);

    initialized.complete();
    await Future.wait(calls);
  });

  group('connect', () {
    test('returns the picked account\'s email after authorizing drive.appdata '
        'on that account\'s client', () async {
      expect(await service.connect(), 'a@example.com');

      verifyInOrder([
        () => signIn.authenticate(scopeHint: _driveAppData),
        () => accountClient.authorizeScopes(_driveAppData),
      ]);
      verifyNever(() => anyAccountClient.authorizeScopes(any()));
    });

    test('returns null when the user cancels the account picker', () async {
      when(
        () => signIn.authenticate(scopeHint: any(named: 'scopeHint')),
      ).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );

      expect(await service.connect(), isNull);
      verifyNever(() => accountClient.authorizeScopes(any()));
    });

    test('returns null when the consent step reports canceled', () async {
      when(() => accountClient.authorizeScopes(any())).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );

      expect(await service.connect(), isNull);
    });

    test('rethrows other sign-in errors', () {
      when(() => signIn.authenticate(scopeHint: any(named: 'scopeHint')))
          .thenThrow(
            const GoogleSignInException(
              code: GoogleSignInExceptionCode.clientConfigurationError,
            ),
          );

      expect(
        service.connect(),
        throwsA(
          isA<GoogleSignInException>().having(
            (e) => e.code,
            'code',
            GoogleSignInExceptionCode.clientConfigurationError,
          ),
        ),
      );
    });

    test('rethrows unknownError from the consent step (an Android cancel)', () {
      when(() => accountClient.authorizeScopes(any())).thenThrow(
        const GoogleSignInException(
          code: GoogleSignInExceptionCode.unknownError,
        ),
      );

      expect(
        service.connect(),
        throwsA(
          isA<GoogleSignInException>().having(
            (e) => e.code,
            'code',
            GoogleSignInExceptionCode.unknownError,
          ),
        ),
      );
    });
  });

  group('accessToken', () {
    test('returns the silent drive.appdata token with no UI', () async {
      expect(await service.accessToken(), 'tok');

      verify(() => anyAccountClient.authorizationForScopes(_driveAppData));
      verifyNever(
        () => signIn.authenticate(scopeHint: any(named: 'scopeHint')),
      );
      verifyNever(() => anyAccountClient.authorizeScopes(any()));
    });

    test('is null when there is no grant', () async {
      when(() => anyAccountClient.authorizationForScopes(any()))
          .thenAnswer((_) async => null);

      expect(await service.accessToken(), isNull);
    });
  });

  test('clearToken drops the token from the SDK cache', () async {
    await service.clearToken('stale');

    verify(
      () => anyAccountClient.clearAuthorizationToken(accessToken: 'stale'),
    );
  });

  test('signOut signs out and never disconnects', () async {
    await service.signOut();

    verify(() => signIn.signOut());
    verifyNever(() => signIn.disconnect());
  });
}
