import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/user_service.dart';
import '../controllers/app_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AppController(), permanent: true);
    Get.put(AuthService(), permanent: true);
    Get.put(UserService(), permanent: true);
    // Get.put(LocationService(), permanent: true);
  }
}
