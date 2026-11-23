import 'package:firebase_auth/firebase_auth.dart';
import 'readers_data.dart';

Future<String?> registerUser(String name, String email, String password) async {
  try {
    final credential = await FirebaseAuth.instance
      .createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user == null) {
        return 'Faied to create account. Please try again.';
      }

      await user.updateDisplayName(name);
      await ReadersData.instance.saveCurrentProfile(nameOverride: name);
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'weak password' => 'Password is too short. Minimum ',
        'email-already-in-use' => 'This email already in use.',
        'invalid-email' => 'Please check that your email address is correct.',
        'network-request-failed' => 'No internet connection. Check your connection.',
        _ => e.message ?? 'Failed to create account. Please try again.',
      };
    } on FirebaseException catch (e) {
      return 'Account created, but we could not save your profile to the cloud:' '${e.message}';
  }
}