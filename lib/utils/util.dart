import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class Util {
  // static String formatTime(int millisecondsSinceEpoch) {
  //   DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
  //   return DateFormat('hh:mm a').format(dateTime); // Format to 12-hour format
  // }

  static showMessage(BuildContext context, String title, String message, {int time = 1500}) {
    // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
    //   content: Text(message),
    // ));

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white70,
      colorText: Colors.black,
      duration: Duration(milliseconds: time),
    );
  }

  // static Future<XFile?> getCompressedImageMax2MB(XFile originalImage) async {
  //   // Check file size, if > 2MB, compress it
  //   int fileSizeInBytes = await originalImage.length();
  //   double fileSizeInMB = fileSizeInBytes / (1024 * 1024); // Convert to MB
  //
  //   if (fileSizeInMB > 2) {
  //     XFile? compressedImage = await compressImage(originalImage);
  //     return compressedImage;
  //   }
  //
  //   return originalImage; // Return original if already ≤ 2MB
  // }

  /// Compress Image to be ≤ 2MB
  // static Future<XFile?> compressImage(XFile file) async {
  //   final Directory tempDir = await getTemporaryDirectory();
  //   final String targetPath = path.join(tempDir.path, 'compressed_${path.basename(file.path)}');
  //
  //   int quality = 90; // Start with high quality
  //   XFile? compressedFile;
  //
  //   do {
  //     final XFile? result = await FlutterImageCompress.compressAndGetFile(
  //       file.path,
  //       targetPath,
  //       quality: quality,
  //     );
  //
  //     if (result != null) {
  //       compressedFile = XFile(result.path);
  //       int fileSize = await compressedFile.length();
  //       if (fileSize / (1024 * 1024) <= 2) {
  //         return compressedFile; // Stop compressing once ≤ 2MB
  //       }
  //     }
  //     quality -= 10; // Reduce quality step-by-step
  //   } while (quality > 10); // Avoid excessive degradation
  //
  //   return compressedFile; // Return the last compressed version
  // }
}
