import 'package:firebase_auth/firebase_auth.dart';

// CHANGE THIS to the email you will use as the shop owner (use lowercase).
// Register this email in the app once, then it becomes the admin.
const String adminEmail = 'santhosh@gmail.com';

bool isAdmin() {
  final email = FirebaseAuth.instance.currentUser?.email?.toLowerCase();
  return email != null && email == adminEmail.toLowerCase();
}
