import 'dart:typed_data';

import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String boxName = 'checkins';

  // Access the already-opened Hive box.
  static Box get box {
    return Hive.box(boxName);
  }

  // Save one check-in record.
  static Future<void> saveCheckIn({
    required String id,
    required String employeeName,
    required String siteName,
    required String notes,
    required Uint8List imageBytes,
    required double latitude,
    required double longitude,
    required String dateTime,
  }) async {
    final Map<String, dynamic> checkInData = {
      'id': id,
      'employeeName': employeeName,
      'siteName': siteName,
      'notes': notes,
      'imageBytes': imageBytes,
      'latitude': latitude,
      'longitude': longitude,
      'dateTime': dateTime,
    };

    await box.put(id, checkInData);
  }

  // Read all saved check-ins.
  static List<Map<String, dynamic>> getAllCheckIns() {
    return box.values.map((item) {
      return Map<String, dynamic>.from(item as Map);
    }).toList();
  }

  // Delete one check-in using its ID.
  static Future<void> deleteCheckIn(String id) async {
    await box.delete(id);
  }
}
