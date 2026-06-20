import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_web_config.dart';
import '../models/app_user.dart';
import '../models/article.dart';

class AppBackendService {
  AppBackendService._();

  static final AppBackendService instance = AppBackendService._();

  static const _sessionKey = 'isLoggedIn';
  static const _currentUserKey = 'currentUser';

  SharedPreferences? _prefs;
  bool _isInitialized = false;
  bool _isFirebaseAvailable = false;
  String? _startupError;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _firebaseFavoritesSubscription;

  bool get isFirebaseAvailable => _isFirebaseAvailable;
  String? get startupError => _startupError;

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    _prefs = await SharedPreferences.getInstance();

    try {
      if (kIsWeb) {
        if (!FirebaseWebConfig.isConfigured) {
          throw Exception('Firebase Web Config belum diisi.');
        }

        await Firebase.initializeApp(options: FirebaseWebConfig.options);
      } else {
        await Firebase.initializeApp();
      }
      _isFirebaseAvailable = true;
      _startupError = null;
    } catch (error) {
      _isFirebaseAvailable = false;
      _startupError = error.toString();
      debugPrint('Firebase initialization failed: $error');
    }

    _isInitialized = true;
  }

  Future<bool> isLoggedIn() async {
    await initialize();
    return _isFirebaseAvailable && FirebaseAuth.instance.currentUser != null;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String instagram,
  }) async {
    await initialize();
    _ensureFirebaseAvailable();

    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);

    await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
      'name': name,
      'email': email,
      'instagram': instagram,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await FirebaseAuth.instance.signOut();
    return true;
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await initialize();
    _ensureFirebaseAvailable();

    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(credential.user!.uid)
        .get();

    final data = doc.data() ?? <String, dynamic>{};
    final appUser = AppUser(
      id: credential.user!.uid,
      name: data['name'] as String? ?? 'User',
      email: credential.user!.email ?? email,
      instagram: data['instagram'] as String? ?? '',
    );

    await _persistCurrentUser(appUser);
    return appUser;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await initialize();
    _ensureFirebaseAvailable();
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<AppUser?> getCurrentUser() async {
    await initialize();
    _ensureFirebaseAvailable();

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      return null;
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    final data = doc.data() ?? <String, dynamic>{};

    final appUser = AppUser(
      id: firebaseUser.uid,
      name: data['name'] as String? ?? 'User',
      email: firebaseUser.email ?? '',
      instagram: data['instagram'] as String? ?? '',
    );

    await _persistCurrentUser(appUser);
    return appUser;
  }

  Future<void> logout() async {
    await initialize();
    _ensureFirebaseAvailable();
    await FirebaseAuth.instance.signOut();

    await _prefs?.setBool(_sessionKey, false);
    await _prefs?.remove(_currentUserKey);
    await _firebaseFavoritesSubscription?.cancel();
    _firebaseFavoritesSubscription = null;
  }

  Future<bool> isFavorite(int articleId) async {
    await initialize();
    _ensureFirebaseAvailable();
    final user = await getCurrentUser();
    if (user == null) {
      return false;
    }

    final doc = await FirebaseFirestore.instance
        .collection('favorites')
        .doc('${user.id}_$articleId')
        .get();
    return doc.exists;
  }

  Future<void> toggleFavorite(Article article) async {
    await initialize();
    _ensureFirebaseAvailable();
    final user = await getCurrentUser();
    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final docRef = FirebaseFirestore.instance
        .collection('favorites')
        .doc('${user.id}_${article.id}');
    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set({
        'userId': user.id,
        'articleId': article.id,
        'title': article.title,
        'summary': article.summary,
        'imageUrl': article.imageUrl,
        'newsSite': article.newsSite,
        'url': article.url,
        'publishedAt': article.publishedAt?.toIso8601String(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<List<Article>> getFavorites() async {
    await initialize();
    _ensureFirebaseAvailable();
    final user = await getCurrentUser();
    if (user == null) {
      return [];
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('favorites')
        .where('userId', isEqualTo: user.id)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => _articleFromFavoriteMap(doc.data()))
        .toList();
  }

  Stream<List<Article>> watchFavorites() async* {
    await initialize();
    _ensureFirebaseAvailable();
    final user = await getCurrentUser();
    if (user == null) {
      yield <Article>[];
      return;
    }

    yield* FirebaseFirestore.instance
        .collection('favorites')
        .where('userId', isEqualTo: user.id)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _articleFromFavoriteMap(doc.data()))
              .toList(),
        );
  }

  Future<List<Map<String, String>>> getNotifications() async {
    final currentUser = await getCurrentUser();
    return [
      {
        'title': 'Headline terbaru siap dibaca',
        'message': 'Portal SpaceNews Core memuat berita sains terbaru hari ini.',
        'time': 'Baru saja',
      },
      {
        'title': 'Mode aplikasi aktif',
        'message': _isFirebaseAvailable
            ? 'Firebase aktif dan sinkronisasi cloud berjalan.'
            : 'Firebase belum tersedia. Periksa konfigurasi project dan Authentication.',
        'time': '5 menit lalu',
      },
      {
        'title': 'Akun terdeteksi',
        'message': currentUser == null
            ? 'Login untuk menyimpan favorit dan melihat profil.'
            : 'Halo ${currentUser.name}, sesi login kamu masih aktif.',
        'time': '15 menit lalu',
      },
    ];
  }

  Future<void> _persistCurrentUser(AppUser user) async {
    await _prefs?.setBool(_sessionKey, true);
    await _prefs?.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  Article _articleFromFavoriteMap(Map<String, dynamic> data) {
    return Article(
      id: data['articleId'] as int? ?? 0,
      title: data['title'] as String? ?? '',
      summary: data['summary'] as String?,
      imageUrl: data['imageUrl'] as String?,
      newsSite: data['newsSite'] as String?,
      url: data['url'] as String?,
      publishedAt: _tryParseDateTime(data['publishedAt'] as String?),
    );
  }

  DateTime? _tryParseDateTime(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  void _ensureFirebaseAvailable() {
    if (!_isFirebaseAvailable) {
      throw Exception(
        _startupError ?? 'Firebase belum tersedia. Periksa konfigurasi project.',
      );
    }
  }
}
