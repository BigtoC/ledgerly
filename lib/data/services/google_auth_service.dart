import 'package:google_sign_in/google_sign_in.dart';

/// Gets the `drive.appdata` grant and its access tokens from
/// `google_sign_in` 7.x, for Google Drive backup.
///
/// The constructor has no side effects: `initialize` runs on the first
/// call, so a launch that never backs up never touches the plugin. The
/// service makes no HTTP request and logs nothing.
class GoogleAuthService(final GoogleSignIn _signIn) {
  static const List<String> _scopes = [
    'https://www.googleapis.com/auth/drive.appdata',
  ];

  /// The Web OAuth client of the `ledgerly-app-backup` Cloud project
  /// (spec P1, D-23). Android's Credential Manager needs it as
  /// `serverClientId`. OAuth client IDs for installed apps are not secrets;
  /// the client's secret is never used, because no server auth code is
  /// requested.
  static const String _webClientId =
      '842052677498-9bmshpe5m0ltlgdki05qk1pp2pqege6q'
      '.apps.googleusercontent.com';

  // initialize() must run exactly once per process, including across the
  // in-process restart that builds a new container and a new service.
  // Keyed by the GoogleSignIn object; production has one,
  // GoogleSignIn.instance.
  static final Expando<Future<void>> _initialized = Expando();

  Future<void> _ready() => _initialized[_signIn] ??= _signIn.initialize(
    serverClientId: _webClientId,
  );

  /// From a user tap only. Returns the picked account's email once the
  /// scope is granted, or null when the user cancels. Android reports a
  /// cancelled consent step as `unknownError`, which rethrows like every
  /// other [GoogleSignInException].
  Future<String?> connect() async {
    await _ready();
    try {
      final account = await _signIn.authenticate(scopeHint: _scopes);
      await account.authorizationClient.authorizeScopes(_scopes);
      return account.email;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// A token with no UI, or null when there is no grant. It names no
  /// account, so the caller checks whose token it is (D-19).
  Future<String?> accessToken() async {
    await _ready();
    final authorization = await _signIn.authorizationClient
        .authorizationForScopes(_scopes);
    return authorization?.accessToken;
  }

  /// After a 401: drops [token] from the SDK's cache, so the next
  /// [accessToken] gets a fresh one.
  Future<void> clearToken(String token) async {
    await _ready();
    await _signIn.authorizationClient.clearAuthorizationToken(
      accessToken: token,
    );
  }

  /// This device only: clears the SDK's sign-in state and revokes nothing
  /// (D-16), so it never calls `disconnect()`. Can throw a
  /// `PlatformException` on Android.
  Future<void> signOut() async {
    await _ready();
    await _signIn.signOut();
  }
}
