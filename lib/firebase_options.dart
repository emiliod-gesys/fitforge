import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Opciones de Firebase desde `--dart-define-from-file`.
/// Obtén los valores en Firebase Console → Configuración del proyecto → Tus apps.
abstract final class DefaultFirebaseOptions {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _messagingSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  /// iOS no puede reutilizar el app id de Android: Firebase lo rechaza y
  /// entonces nunca se guarda un token.
  static bool get isConfigured {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return _iosApiKey.isNotEmpty &&
          _iosAppId.contains(':ios:') &&
          _messagingSenderId.isNotEmpty &&
          _projectId.isNotEmpty;
    }
    return _apiKey.isNotEmpty &&
        _appId.isNotEmpty &&
        _messagingSenderId.isNotEmpty &&
        _projectId.isNotEmpty;
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('FORGEN push no está configurado para web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Push no soportado en esta plataforma.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: _apiKey,
    appId: _appId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: _iosApiKey,
    appId: _iosAppId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
    iosBundleId: 'io.fitforge.app',
  );
}
