import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String plan; // 'free', 'pro', 'premium'
  final String role; // 'user', 'admin'
  final String createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.plan = 'free',
    this.role = 'user',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'plan': plan,
        'role': role,
        'createdAt': createdAt,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        plan: json['plan'] ?? 'free',
        role: json['role'] ?? 'user',
        createdAt: json['createdAt'],
      );

  UserModel copyWith({String? name, String? plan, String? role}) => UserModel(
        id: id,
        name: name ?? this.name,
        email: email,
        plan: plan ?? this.plan,
        role: role ?? this.role,
        createdAt: createdAt,
      );
}

class AuthProvider extends ChangeNotifier {
  final bool _firebaseAvailable;
  final String? _firebaseInitError;

  FirebaseAuth? _firebaseAuth;
  FirebaseFirestore? _firestore;

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _serviceError;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String get userPlan => _currentUser?.plan ?? 'free';
  bool get isAdmin => _currentUser?.role == 'admin';
  String? get serviceError => _serviceError;
  bool get isAuthAvailable => _firebaseAvailable;
  bool get isGoogleSignInSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  AuthProvider({
    bool firebaseAvailable = true,
    String? firebaseInitError,
  })  : _firebaseAvailable = firebaseAvailable,
        _firebaseInitError = firebaseInitError {
    if (!_firebaseAvailable) {
      _isLoading = false;
      _serviceError = _firebaseInitError ??
          'Authentication is currently unavailable because Firebase could not start.';
      return;
    }

    try {
      _firebaseAuth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _firebaseAuth!.authStateChanges().listen(_onAuthStateChanged);
    } catch (e) {
      _isLoading = false;
      _serviceError =
          'Authentication is currently unavailable. Firebase is not ready yet.';
      debugPrint('Auth provider initialization error: $e');
    }
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    final firestore = _firestore;
    if (firestore == null) {
      _currentUser = null;
      _isLoading = false;
      _serviceError =
          'Authentication is currently unavailable. Firestore is not ready.';
      notifyListeners();
      return;
    }

    try {
      if (firebaseUser != null) {
        // Fetch user data from firestore
        final doc =
            await firestore.collection('users').doc(firebaseUser.uid).get();

        if (doc.exists) {
          _currentUser = UserModel.fromJson(doc.data()!);

          // Force admin role if matching target email and currently not admin
          if (_currentUser!.email == 'salmanyousafzai736@gmail.com' &&
              _currentUser!.role != 'admin') {
            _currentUser = _currentUser!.copyWith(role: 'admin');
            await firestore
                .collection('users')
                .doc(firebaseUser.uid)
                .update({'role': 'admin'});
          }
        } else {
          // Create new user record
          final initialRole =
              firebaseUser.email == 'salmanyousafzai736@gmail.com'
                  ? 'admin'
                  : 'user';

          final newUser = UserModel(
            id: firebaseUser.uid,
            name: firebaseUser.displayName ?? '',
            email: firebaseUser.email ?? '',
            plan: 'free',
            role: initialRole,
            createdAt: firebaseUser.metadata.creationTime?.toIso8601String(),
          );
          await firestore
              .collection('users')
              .doc(firebaseUser.uid)
              .set(newUser.toJson());
          _currentUser = newUser;
        }
      } else {
        _currentUser = null;
      }
      _serviceError = null;
    } on FirebaseException catch (e) {
      _currentUser = null;
      _serviceError = _mapFirestoreError(e.code);
    } catch (e) {
      _currentUser = null;
      _serviceError =
          'We could not load your account details right now. Please try again.';
      debugPrint('Auth state change error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!_firebaseAvailable || _firebaseAuth == null) {
      return _firebaseUnavailableMessage();
    }

    try {
      final credential = await _firebaseAuth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Set display name
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      // Trigger state update with the new display name
      await _onAuthStateChanged(_firebaseAuth!.currentUser);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } on FirebaseException catch (e) {
      return _mapFirestoreError(e.code);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (!_firebaseAvailable || _firebaseAuth == null) {
      return _firebaseUnavailableMessage();
    }

    try {
      final credential = await _firebaseAuth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _onAuthStateChanged(credential.user);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } on FirebaseException catch (e) {
      return _mapFirestoreError(e.code);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> logout() async {
    if (_firebaseAuth == null) return;
    if (isGoogleSignInSupported) {
      await GoogleSignIn().signOut();
    }
    await _firebaseAuth!.signOut();
  }

  Future<String?> signInWithGoogle() async {
    if (!_firebaseAvailable || _firebaseAuth == null) {
      return _firebaseUnavailableMessage();
    }
    if (!isGoogleSignInSupported) {
      return 'Google Sign-In is not available on this platform yet.';
    }

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null; // Cancelled by user

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth!.signInWithCredential(credential);

      // Set display name if it's a new user
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        await userCredential.user?.updateDisplayName(googleUser.displayName);
      }
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } on FirebaseException catch (e) {
      return _mapFirestoreError(e.code);
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      return 'Something went wrong with Google Sign-In.';
    }
  }

  Future<void> upgradePlan(String plan) async {
    final firestore = _firestore;
    if (_currentUser == null || firestore == null) return;
    _currentUser = _currentUser!.copyWith(plan: plan);

    // Persist plan in firestore
    await firestore
        .collection('users')
        .doc(_currentUser!.id)
        .update({'plan': plan});
    notifyListeners();
  }

  String _firebaseUnavailableMessage() {
    return _firebaseInitError ??
        'Authentication is currently unavailable because Firebase did not initialize.';
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase yet.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  String _mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'The database rejected this request. Please review your Firestore rules.';
      case 'unavailable':
        return 'The database is temporarily unavailable. Please try again.';
      case 'not-found':
        return 'A required backend resource was not found.';
      default:
        return 'We could not reach the app database right now. Please try again.';
    }
  }
}
