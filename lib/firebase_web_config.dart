import 'package:firebase_core/firebase_core.dart';

class FirebaseWebConfig {
  static const String apiKey = 'AIzaSyD02Evy2xDtwMoGHDAD4Wtx1RCRX12hbLU';
  static const String appId = '1:21743422405:web:3adcaabf10fdb9ad1ad9ac';
  static const String messagingSenderId = '21743422405';
  static const String projectId = 'remidi-pab-551eb';
  static const String authDomain = 'remidi-pab-551eb.firebaseapp.com';
  static const String storageBucket = 'remidi-pab-551eb.firebasestorage.app';
  static const String measurementId = 'G-3DC3D9PT9V';

  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        authDomain: authDomain.isEmpty ? null : authDomain,
        storageBucket: storageBucket.isEmpty ? null : storageBucket,
        measurementId: measurementId.isEmpty ? null : measurementId,
      );
}
