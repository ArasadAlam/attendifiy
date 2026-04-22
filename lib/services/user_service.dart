import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/user_model.dart';

class UserService {
  final _firestore = FirebaseFirestore.instance;

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();

    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }
}