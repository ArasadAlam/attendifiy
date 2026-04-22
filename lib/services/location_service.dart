// import 'package:app_settings/app_settings.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
//
// class LocationService {
//   Future<bool> checkAndRequestLocation() async {
//     bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
//
//     if (!isLocationEnabled) {
//       await Geolocator.openLocationSettings();
//       isLocationEnabled = await Geolocator.isLocationServiceEnabled();
//     }
//
//     return isLocationEnabled;
//   }
//
//   Future<Position?> determinePosition() async {
//     bool isLocationEnabled = await checkAndRequestLocation();
//
//     if (!isLocationEnabled) {
//       Get.snackbar("Error", "Please enable location services");
//       return null;
//     }
//
//     LocationPermission permission = await Geolocator.checkPermission();
//
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//
//       if (permission == LocationPermission.denied) {
//         Get.snackbar("Permission Denied", "Location permission is required");
//         return null;
//       }
//     }
//
//     if (permission == LocationPermission.deniedForever) {
//       Get.defaultDialog(
//         title: "Permission Required",
//         middleText: "Location permission permanently denied.\n\nEnable it from settings.",
//         textConfirm: "Open Settings",
//         onConfirm: () {
//           AppSettings.openAppSettings();
//           Get.back();
//         },
//       );
//       return null;
//     }
//
//     return await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high));
//   }
// }
//
// // class LocationService {
// //   Future<bool> checkAndRequestLocation() async {
// //     bool isLocationEnabled;
// //
// //     // Check if location services are enabled..
// //     isLocationEnabled = await Geolocator.isLocationServiceEnabled();
// //     if (!isLocationEnabled) {
// //       // Open location settings..
// //       await Geolocator.openLocationSettings();
// //     }
// //     if (isLocationEnabled) {
// //       return true;
// //     } else {
// //       return false;
// //     }
// //   }
// //
// //   /// Determine the current position of the device.
// //   ///
// //   /// When the location services are not enabled or permissions
// //   /// are denied the `Future` will return an error.
// //   Future<Position> determinePosition() async {
// //     LocationPermission permission;
// //
// //     Future<bool> results = checkAndRequestLocation();
// //     bool isLocationEnabled = await results;
// //
// //     if (!isLocationEnabled) {
// //       // Location services are not enabled don't continue
// //       // accessing the position and request users of the
// //       // App to enable the location services.
// //       return Future.error('Location services are disabled.');
// //     }
// //
// //     permission = await Geolocator.checkPermission();
// //
// //     if (permission == LocationPermission.denied) {
// //       permission = await Geolocator.requestPermission();
// //       if (permission == LocationPermission.denied) {
// //         Util.showMessage(Get.context!, "ALLOW LOCATION ACCESS!", "Allow location access to continue.", time: 3000);
// //         // Permissions are denied, next time you could try
// //         // requesting permissions again (this is also where
// //         // Android's shouldShowRequestPermissionRationale
// //         // returned true. According to Android guidelines
// //         // your App should show an explanatory UI now.
// //         return Future.error('Location permissions are denied');
// //       }
// //     }
// //
// //     if (permission == LocationPermission.deniedForever) {
// //       Util.showMessage(Get.context!, "ACCESS DENIED!",
// //           "Location access denied by system. Give location permission manually to continue.",
// //           time: 3000);
// //       // Permissions are denied forever, handle appropriately.
// //       // Wait for the error message and then go to app settings..
// //       await Future.delayed(const Duration(seconds: 3));
// //       AppSettings.openAppSettings();
// //       return Future.error('Location permissions are permanently denied, we cannot request permissions.');
// //     }
// //
// //     // When we reach here, permissions are granted and we can
// //     // continue accessing the position of the device.
// //     final LocationSettings locationSettings = LocationSettings(accuracy: LocationAccuracy.high);
// //
// //     Position position = await Geolocator.getCurrentPosition(locationSettings: locationSettings);
// //
// //     return position;
// //   }
// // }
