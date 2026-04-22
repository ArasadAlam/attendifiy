import 'package:get/get.dart';
import '../data/models/user_model.dart';

class AppController extends GetxController {
  Rxn<UserModel> currentUser = Rxn<UserModel>();

  bool get isAdmin => currentUser.value?.role == 'admin';
  bool get isEmployee => currentUser.value?.role == 'employee';
}