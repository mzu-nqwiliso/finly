import 'package:google_sign_in/google_sign_in.dart';

class GoogleCredentials {
  const GoogleCredentials({required this.idToken, required this.accessToken});

  final String idToken;
  final String accessToken;
}

class GoogleCredentialsException implements Exception {
  const GoogleCredentialsException();
}

abstract interface class GoogleAuthService {
  Future<GoogleCredentials> authenticate();

  Future<void> signOut();
}

class GoogleAuthServiceImpl implements GoogleAuthService {
  GoogleAuthServiceImpl({
    required this.googleSignIn,
    required this.webClientId,
  });

  final GoogleSignIn googleSignIn;
  final String webClientId;

  Future<void>? _initialization;

  Future<void> _initialize() {
    return _initialization ??= googleSignIn.initialize(
      serverClientId: webClientId,
    );
  }

  @override
  Future<void> signOut() async {
    await _initialize();
    await googleSignIn.signOut();
  }

  @override
  Future<GoogleCredentials> authenticate() async {
    await _initialize();

    final account = await googleSignIn.authenticate();

    final idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw const GoogleCredentialsException();
    }

    const scopes = ['email', 'profile'];

    final authorization =
        await account.authorizationClient.authorizationForScopes(scopes) ??
        await account.authorizationClient.authorizeScopes(scopes);

    final accessToken = authorization.accessToken;

    if (accessToken.isEmpty) {
      throw const GoogleCredentialsException();
    }

    return GoogleCredentials(idToken: idToken, accessToken: accessToken);
  }
}
