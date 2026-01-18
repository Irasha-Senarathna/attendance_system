import 'package:firebase_auth/firebase_auth.dart';
import 'db_service.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DbService _dbService = DbService();

  // ---------------- SIGN IN ----------------
  /// Signs in a user with email & password.
  /// Returns the Firebase User object on success.
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Show real Firebase error for debugging
      print("FirebaseAuthException: ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      print("Unknown login error: $e");
      rethrow;
    }
  }

  // ---------------- SIGN OUT ----------------
  /// Signs out the current user
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---------------- CREATE EMPLOYEE ----------------
  /// Creates a new employee account with email, password, and name
  /// Stores the user in Firestore under 'users' collection
  /// Returns null if successful, or an error message if failed
  Future<String?> createEmployee(
      String email,
      String password,
      String name,
      ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        UserModel newUser = UserModel(
          uid: user.uid,
          email: email,
          role: 'employee',
          name: name,
        );

        // Save user in Firestore
        await _dbService.saveUser(newUser);
        return null; // success
      }
      return "User creation failed";
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // ---------------- CURRENT USER ID ----------------
  /// Returns the UID of the currently logged-in user, or null if not logged in
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }
}
