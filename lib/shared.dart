import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SharedData {
  static final SharedData _instance = SharedData._internal();
  SharedData._internal();
  factory SharedData() => _instance;

  String userPlace = '';
  String ccurrentYear = '';
  String zone = '';
  bool isAdmin = false;
  bool isYearFrozen = false;
  String? adminUsername;
  String? viewingAsUsername;
}

final sharedData = SharedData();

Future<bool> checkDatabaseFreezeStatus({
  required String username,
  required String year,
}) async {
  try {
    final dbRef = FirebaseDatabase.instance.ref();

    // 1. Check Global Financial Year Freeze
    final yearSnap = await dbRef.child('_admin/frozen_years/$year').get();
    if (yearSnap.exists && yearSnap.value == true) {
      return true;
    }

    // 2. Check User Freeze across ALL Financial Years
    final userAllYearsSnap = await dbRef.child('_admin/frozen_users/$username/all_years').get();
    if (userAllYearsSnap.exists && userAllYearsSnap.value == true) {
      return true;
    }

    // 3. Check User Freeze for SPECIFIC Financial Year
    final userSpecificYearSnap = await dbRef.child('_admin/frozen_users/$username/years/$year').get();
    if (userSpecificYearSnap.exists && userSpecificYearSnap.value == true) {
      return true;
    }
  } catch (e) {
    debugPrint('Error checking database freeze status: $e');
  }
  return false;
}

bool checkYearFrozenAndShowDialog(BuildContext context) {
  if (sharedData.isYearFrozen && !sharedData.isAdmin) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: Color(0xFFDC2626)),
            SizedBox(width: 12),
            Text('Data Frozen / Read-Only'),
          ],
        ),
        content: Text(
          'Data for user "${sharedData.viewingAsUsername ?? sharedData.userPlace.split('/').last}" in Financial Year ${sharedData.ccurrentYear} has been frozen by the Administrator.\n\nAll entries are strictly read-only. Contact your administrator to unfreeze.',
          style: const TextStyle(fontSize: 15, height: 1.4, color: Color(0xFF334155)),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Acknowledge'),
          ),
        ],
      ),
    );
    return true;
  }
  return false;
}

Map<String, Map<String, dynamic>> parseFirebaseSnapshotToMap(dynamic snapshotValue) {
  Map<String, Map<String, dynamic>> result = {};
  if (snapshotValue == null) return result;

  if (snapshotValue is Map) {
    snapshotValue.forEach((key, value) {
      if (value is Map) {
        result[key.toString()] = Map<String, dynamic>.from(value);
      }
    });
  } else if (snapshotValue is List) {
    for (int i = 0; i < snapshotValue.length; i++) {
      final value = snapshotValue[i];
      if (value is Map) {
        final mapVal = Map<String, dynamic>.from(value);
        final bioId = mapVal['biometricid']?.toString() ??
            mapVal['biometricId']?.toString() ??
            i.toString();
        result[bioId] = mapVal;
      }
    }
  }
  return result;
}

/// Checks whether the EPF wage ceiling is ₹25,000 (effective October 2026 salary onwards).
/// Before October 2026, the ceiling is ₹15,000 (max EPF ₹1,800).
/// From October 2026 onwards, the ceiling is ₹25,000 (max EPF ₹3,000).
bool isEpfWageCeiling25k(String monthKey, String financialYear) {
  if (financialYear.trim().isEmpty) return false;
  final startYear = int.tryParse(financialYear.substring(0, 4));
  if (startYear == null) return false;

  final mKey = monthKey.toLowerCase().trim();
  int calMonth;
  int calYear = startYear;

  switch (mKey) {
    case 'jan':
      calMonth = 1;
      calYear = startYear + 1;
      break;
    case 'feb':
      calMonth = 2;
      calYear = startYear + 1;
      break;
    case 'mar':
      calMonth = 3;
      break;
    case 'apr':
      calMonth = 4;
      break;
    case 'may':
      calMonth = 5;
      break;
    case 'jun':
      calMonth = 6;
      break;
    case 'jul':
      calMonth = 7;
      break;
    case 'aug':
      calMonth = 8;
      break;
    case 'sept':
    case 'sep':
      calMonth = 9;
      break;
    case 'oct':
      calMonth = 10;
      break;
    case 'nov':
      calMonth = 11;
      break;
    case 'dec':
      calMonth = 12;
      break;
    default:
      calMonth = 3;
  }

  if (calYear > 2026) return true;
  if (calYear == 2026 && calMonth >= 10) return true;
  return false;
}

int getEpfWageCeiling(String monthKey, String financialYear) {
  return isEpfWageCeiling25k(monthKey, financialYear) ? 25000 : 15000;
}

int getMaxEpfContribution(String monthKey, String financialYear) {
  return isEpfWageCeiling25k(monthKey, financialYear) ? 3000 : 1800;
}

