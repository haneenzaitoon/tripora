import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class Validators {
  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w\.\-+]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != original) return 'Passwords do not match';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v.trim())
        ? null
        : 'Enter a valid phone number';
  }
}

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String bio;
  final String photoUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.bio = '',
    this.photoUrl = '',
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    final ts = map['createdAt'];
    return UserModel(
      uid: uid,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      bio: (map['bio'] ?? '') as String,
      photoUrl: (map['photoUrl'] ?? '') as String,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'bio': bio,
        'photoUrl': photoUrl,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? bio,
    String? photoUrl,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        phone: phone ?? this.phone,
        bio: bio ?? this.bio,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt,
      );
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> signUp(String email, String password, String name) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    }
  }

  Future<User> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    }
  }

  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name.trim());
  }

  Future<void> signOut() => _auth.signOut();

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak (min 6 characters).';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class UserService {
  final CollectionReference<Map<String, dynamic>> _users =
      FirebaseFirestore.instance.collection('users');

  Future<void> createUser(UserModel user) =>
      _users.doc(user.uid).set(user.toMap());

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Stream<UserModel?> watchUser(String uid) => _users.doc(uid).snapshots().map(
        (doc) => (doc.exists && doc.data() != null)
            ? UserModel.fromMap(doc.data()!, doc.id)
            : null,
      );

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).update(data);
}

class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  final UserService _users = UserService();

  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _auth.currentUser != null;

  AuthProvider() {
    _auth.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? u) async {
    if (u == null) {
      _user = null;
      notifyListeners();
      return;
    }
    try {
      final fetched = await _users.getUser(u.uid);
      if (fetched != null) {
        _user = fetched;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) =>
      _run(() async {
        final u = await _auth.signUp(email, password, name);
        final model = UserModel(
          uid: u.uid,
          name: name.trim(),
          email: email.trim(),
          phone: phone.trim(),
          createdAt: DateTime.now(),
        );
        await _users.createUser(model);
        _user = model;
      });

  Future<bool> signIn(String email, String password) => _run(() async {
        final u = await _auth.signIn(email, password);
        _user = await _users.getUser(u.uid);
      });

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordReset(email));

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String bio,
  }) =>
      _run(() async {
        final current = _user;
        if (current == null) throw AuthException('No user loaded.');
        await _users.updateUser(current.uid, {
          'name': name.trim(),
          'phone': phone.trim(),
          'bio': bio.trim(),
        });
        await _auth.updateDisplayName(name);
        _user = current.copyWith(
          name: name.trim(),
          phone: phone.trim(),
          bio: bio.trim(),
        );
      });

  Future<void> signOut() async {
    await _auth.signOut();
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } on FirebaseException catch (e) {
      _error = e.code == 'unavailable'
          ? 'No internet connection. Please try again.'
          : (e.message ?? 'Something went wrong.');
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}