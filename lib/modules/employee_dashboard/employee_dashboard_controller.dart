import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/location_service.dart';
import '../../controllers/app_controller.dart';

class EmployeeDashboardController extends GetxController {
  // final LocationService _locationService = Get.find();
  final AppController _appController = Get.find();

  Rx<Position?> currentPosition = Rx<Position?>(null);

  var isInsideOffice = false.obs;
  var isLoading = false.obs;

  double officeLat = 28.585744329223125;
  double officeLng = 77.31255879604815;
  double officeRadius = 100;

  @override
  void onInit() {
    super.onInit();
    // init();
  }

  // Future<void> init() async {
  //   isLoading.value = true;
  //
  //   // 🔥 Wait until user is available
  //   while (_appController.currentUser.value == null) {
  //     await Future.delayed(const Duration(milliseconds: 100));
  //   }
  //
  //   // await fetchCompanyLocation();
  //   // await fetchUserLocation();
  //
  //   isLoading.value = false;
  // }

  // 📍 Fetch office location
  // Future<void> fetchCompanyLocation() async {
  //   final user = _appController.currentUser.value;
  //
  //   if (user == null) {
  //     print("User is null ❌");
  //     return;
  //   }
  //
  //   final companyId = user.companyId;
  //
  //   final doc = await FirebaseFirestore.instance.collection('companies').doc(companyId).get();
  //
  //   if (!doc.exists) {
  //     Get.snackbar("Error", "Company not found");
  //     return;
  //   }
  //
  //   final data = doc.data()!;
  //
  //   officeLat = data['officeLocation']['lat'];
  //   officeLng = data['officeLocation']['lng'];
  //   officeRadius = (data['radius'] as num).toDouble();
  // }

  // 📍 Use LocationService here
  // Future<void> fetchUserLocation() async {
  //   final position = await _locationService.determinePosition();
  //
  //   if (position == null) return;
  //
  //   currentPosition.value = position;
  //
  //   checkOfficeRadius();
  // }

  // 📏 Radius logic
  // void checkOfficeRadius() {
  //   final pos = currentPosition.value;
  //   if (pos == null) return;
  //
  //   double distance = Geolocator.distanceBetween(pos.latitude, pos.longitude, officeLat, officeLng);
  //
  //   isInsideOffice.value = distance <= officeRadius;
  // }

  // 🔘 Check-in
  // Future<void> checkIn() async {
  //   if (!isInsideOffice.value) {
  //     Get.snackbar("Error", "You are outside office area");
  //     return;
  //   }
  //
  //   final user = _appController.currentUser.value!;
  //   final now = DateTime.now();
  //   final today = "${now.year}-${now.month}-${now.day}";
  //
  //   final existing = await FirebaseFirestore.instance
  //       .collection('attendance')
  //       .where('userId', isEqualTo: user.id)
  //       .where('date', isEqualTo: today)
  //       .get();
  //
  //   if (existing.docs.isNotEmpty) {
  //     Get.snackbar("Info", "Already checked in today");
  //     return;
  //   }
  //
  //   await FirebaseFirestore.instance.collection('attendance').add({
  //     "userId": user.id,
  //     "companyId": user.companyId,
  //     "date": today,
  //     "checkIn": now,
  //     "status": "present",
  //     "createdAt": now,
  //     "checkInLocation": {"lat": currentPosition.value!.latitude, "lng": currentPosition.value!.longitude},
  //   });
  //
  //   Get.snackbar("Success", "Checked in successfully");
  // }
}
