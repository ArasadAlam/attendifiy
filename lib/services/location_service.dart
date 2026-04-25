import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:app_settings/app_settings.dart';

class LocationService {
  Future<Position> getCurrentLocation() async {
    /// 🔹 Step 1: Check permission FIRST
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        Get.snackbar("Permission Required", "Location permission is required to check in");
        throw Exception("Location permission denied");
      }
    }

    /// 🔹 Step 2: Handle permanently denied
    if (permission == LocationPermission.deniedForever) {
      Get.defaultDialog(
        title: "Permission Required",
        middleText: "Location permission is permanently denied.\nPlease enable it from settings.",
        textConfirm: "Open Settings",
        textCancel: "Cancel",
        onConfirm: () {
          AppSettings.openAppSettings();
          Get.back();
        },
      );
      throw Exception("Permission permanently denied");
    }

    /// 🔹 Step 3: Check if GPS is ON
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      Get.defaultDialog(
        title: "Enable Location",
        middleText: "Please enable location services (GPS) to continue.",
        textConfirm: "Open Settings",
        textCancel: "Cancel",
        onConfirm: () async {
          await Geolocator.openLocationSettings();
          Get.back();
        },
      );
      throw Exception("Location services disabled");
    }

    /// 🔹 Step 4: Get location
    return await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high));
  }

  /// 📏 Distance calculation
  double calculateDistanceMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    const earthRadius = 6371000;

    final dLat = _degToRad(endLat - startLat);
    final dLng = _degToRad(endLng - startLng);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(startLat)) * cos(_degToRad(endLat)) * sin(dLng / 2) * sin(dLng / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);
}
