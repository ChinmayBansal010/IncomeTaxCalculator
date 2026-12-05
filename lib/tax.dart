import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:incometax/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:universal_html/html.dart' show AnchorElement;
import 'dart:convert';
import 'dart:io';

final biometricIdController = TextEditingController();
final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
DatabaseReference bioRef = _dbRef.child(sharedData.userPlace);
Map<String, Map<String, dynamic>> biometricData = {};
bool isLoading = true;
bool shouldRefetch = true;
String errorMessage = '';
TextEditingController searchController = TextEditingController();

Map<String?, dynamic> itaxnewData = {};
Map<String?, dynamic> itaxoldData = {};

Map<String?, dynamic> novData = {};
Map<String?, dynamic> decData = {};
Map<String?, dynamic> janData = {};

bool _isExportingTaxExcel = false;

Future<Object> fetchData() async {
  try {
    DatabaseEvent event = await bioRef.child('maindata').once();
    DataSnapshot snapshot = event.snapshot;

    if (snapshot.exists && snapshot.value is Map) {
      Map<Object?, Object?> rawData = snapshot.value as Map<Object?, Object?>;
      Map<String, Map<String, dynamic>> data = {};

      rawData.forEach((key, value) {
        if (key is String && value is Map) {
          data[key] = Map<String, dynamic>.from(value);
        }
      });
      biometricData = data;
      return {};
    } else {
      biometricData = {};
      return {};
    }
  } catch (e) {
    return e;
  }
}

Future<dynamic> fetchItaxnewdata(String biometricId) async {
  try {
    DatabaseEvent event =
        await bioRef.child('itaxnew').child(biometricId).once();
    DataSnapshot snapshot = event.snapshot;

    if (snapshot.exists && snapshot.value is Map) {
      Map<Object?, Object?> rawData = snapshot.value as Map<Object?, Object?>;
      Map<String?, dynamic> data = rawData.cast<String, dynamic>();
      itaxnewData = data;
      return {};
    } else {
      itaxnewData = {};
      return "No Data";
    }
  } catch (error) {
    itaxnewData = {};
    return error;
  }
}

Future<dynamic> fetchItaxolddata(String biometricId) async {
  try {
    DatabaseEvent event =
        await bioRef.child('itaxold').child(biometricId).once();
    DataSnapshot snapshot = event.snapshot;

    if (snapshot.exists && snapshot.value is Map) {
      Map<Object?, Object?> rawData = snapshot.value as Map<Object?, Object?>;
      Map<String?, dynamic> data = rawData.cast<String, dynamic>();
      itaxoldData = data;
      return {};
    } else {
      itaxoldData = {};
      return "No Data";
    }
  } catch (error) {
    itaxoldData = {};
    return error;
  }
}

Future<Map<String, Map<String?, dynamic>>> fetchAllMonthData(
    String biometricId) async {
  List<String> months = ['jan', 'nov', 'dec'];
  Map<String, Map<String?, dynamic>> allMonthData = {};

  for (String month in months) {
    var res = await fetchMonthData(month, biometricId);
    if (res is Map<String?, dynamic>) {
      allMonthData[month] = res;
    } else {
      allMonthData[month] = {};
    }
  }

  return allMonthData;
}

Future<Object> fetchMonthData(String month, String biometricId) async {
  try {
    DatabaseEvent event =
        await bioRef.child('monthdata').child(month).child(biometricId).once();

    DataSnapshot snapshot = event.snapshot;

    if (snapshot.exists && snapshot.value is Map) {
      Map<Object?, Object?> rawData = snapshot.value as Map<Object?, Object?>;
      Map<String?, dynamic> data = rawData.cast<String, dynamic>();
      return data;
    } else {
      return <String?, dynamic>{};
    }
  } catch (error) {
    return error;
  }
}

Future<void> createExcel([BuildContext? context]) async {
  if (_isExportingTaxExcel) return;
  _isExportingTaxExcel = true;

  final capturedContext = context;
  final ValueNotifier<int> completed = ValueNotifier(0);
  final ValueNotifier<String> currentName = ValueNotifier('');
  BuildContext? dialogCtx;
  bool isDialogShowing = false;

  void closeProgressDialog() {
    if (isDialogShowing && dialogCtx != null && dialogCtx!.mounted) {
      Navigator.of(dialogCtx!, rootNavigator: true).pop();
      isDialogShowing = false;
    }
  }

  if (capturedContext != null && capturedContext.mounted) {
    isDialogShowing = true;
    showDialog(
      context: capturedContext,
      barrierDismissible: false,
      builder: (ctx) {
        dialogCtx = ctx;
        return PopScope(
          canPop: false,
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 3)),
                SizedBox(width: 16),
                Text("Processing TAX Export"),
              ],
            ),
            content: ValueListenableBuilder<int>(
              valueListenable: completed,
              builder: (context, compVal, _) {
                final total = biometricData.length;
                double progress = total > 0 ? compVal / total : 0.0;
                String percent = (progress * 100).toStringAsFixed(1);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Operation: TAX Export",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("$compVal / $total Processed"),
                        Text("$percent%"),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ValueListenableBuilder<String>(
                      valueListenable: currentName,
                      builder: (context, nameVal, _) {
                        return Text(
                          nameVal.isNotEmpty ? "Current: $nameVal" : "",
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  xls.Workbook? workbook;

  try {
    // 1. Bulk Data Fetching via 4 parallel Firebase requests
    final dbRef = FirebaseDatabase.instance.ref().child(sharedData.userPlace);
    final results = await Future.wait([
      dbRef.child('maindata').once(),
      dbRef.child('itaxold').once(),
      dbRef.child('itaxnew').once(),
      dbRef.child('monthdata').once(),
    ]);

    final maindataSnap = results[0].snapshot;
    final itaxoldSnap = results[1].snapshot;
    final itaxnewSnap = results[2].snapshot;
    final monthdataSnap = results[3].snapshot;

    // 2. Build local lookup maps
    Map<String, Map<String, dynamic>> localMainData = {};
    if (maindataSnap.exists && maindataSnap.value is Map) {
      (maindataSnap.value as Map).forEach((k, v) {
        if (k is String && v is Map) {
          localMainData[k] = Map<String, dynamic>.from(v);
        }
      });
    }
    biometricData = localMainData;

    Map<String, Map<String, dynamic>> localItaxOld = {};
    if (itaxoldSnap.exists && itaxoldSnap.value is Map) {
      (itaxoldSnap.value as Map).forEach((k, v) {
        if (k is String && v is Map) {
          localItaxOld[k] = Map<String, dynamic>.from(v);
        }
      });
    }

    Map<String, Map<String, dynamic>> localItaxNew = {};
    if (itaxnewSnap.exists && itaxnewSnap.value is Map) {
      (itaxnewSnap.value as Map).forEach((k, v) {
        if (k is String && v is Map) {
          localItaxNew[k] = Map<String, dynamic>.from(v);
        }
      });
    }

    Map<String, Map<String, dynamic>> allMonthsMap = {};
    if (monthdataSnap.exists && monthdataSnap.value is Map) {
      (monthdataSnap.value as Map).forEach((k, v) {
        if (k is String && v is Map) {
          allMonthsMap[k] = Map<String, dynamic>.from(v);
        }
      });
    }

    Map<String, Map<String, dynamic>> novMap = {};
    if (allMonthsMap['nov'] != null) {
      allMonthsMap['nov']!.forEach((k, v) {
        if (v is Map) novMap[k] = Map<String, dynamic>.from(v);
      });
    }

    Map<String, Map<String, dynamic>> decMap = {};
    if (allMonthsMap['dec'] != null) {
      allMonthsMap['dec']!.forEach((k, v) {
        if (v is Map) decMap[k] = Map<String, dynamic>.from(v);
      });
    }

    Map<String, Map<String, dynamic>> janMap = {};
    if (allMonthsMap['jan'] != null) {
      allMonthsMap['jan']!.forEach((k, v) {
        if (v is Map) janMap[k] = Map<String, dynamic>.from(v);
      });
    }

    // Sort biometric IDs safely
    List<String> biometricIds = localMainData.keys.toList()
      ..sort((a, b) {
        final numA = int.tryParse(a);
        final numB = int.tryParse(b);
        if (numA != null && numB != null) {
          return numA.compareTo(numB);
        }
        return a.compareTo(b);
      });

    int totalCount = biometricIds.length;

    // Initialize Workbook
    workbook = xls.Workbook();
    final xls.Worksheet taxSheet = workbook.worksheets[0];
    taxSheet.name = "TAX";

    final xls.Style commontextStyleBold =
        workbook.styles.add('commontextStyleBold');
    commontextStyleBold.fontName = 'Calibri';
    commontextStyleBold.fontSize = 11;
    commontextStyleBold.bold = true;
    commontextStyleBold.fontColor = '#000000';
    commontextStyleBold.hAlign = xls.HAlignType.left;
    commontextStyleBold.vAlign = xls.VAlignType.center;
    commontextStyleBold.borders.all.color = '#000000';
    commontextStyleBold.borders.all.lineStyle = xls.LineStyle.thin;

    taxSheet.getRangeByName('A1').setText('Biometric ID');
    taxSheet.getRangeByName('B1').setText('Name');
    taxSheet.getRangeByName('C1').setText('Group');
    taxSheet.getRangeByName('D1').setText('Nov');
    taxSheet.getRangeByName('E1').setText('Dec');
    taxSheet.getRangeByName('F1').setText('Jan');
    taxSheet.getRangeByName('G1').setText('TaxOld');
    taxSheet.getRangeByName('H1').setText('Tax/Excess');
    taxSheet.getRangeByName('I1').setText('TaxNew');
    taxSheet.getRangeByName('J1').setText('Tax/Excess');
    taxSheet.getRangeByName('A1:J1').cellStyle = commontextStyleBold;

    int rowIndex = 2;

    // Process employees using local lookup maps
    for (int i = 0; i < totalCount; i++) {
      String key = biometricIds[i];
      final empMain = localMainData[key] ?? {};
      String nameval = empMain['name']?.toString() ?? 'Unknown';
      dynamic groupvalue = empMain['group'] ?? 'Unknown';
      currentName.value = "$nameval (ID: $key)";

      final empOld = localItaxOld[key] ?? {};
      final empNew = localItaxNew[key] ?? {};

      final empNov = novMap[key] ?? {};
      final empDec = decMap[key] ?? {};
      final empJan = janMap[key] ?? {};

      int oldNitpi = int.tryParse(empOld['nitpi']?.toString() ?? '0') ?? 0;
      int oldExcess = int.tryParse(empOld['ep']?.toString() ?? '0') ?? 0;

      int itaxold = 0;
      String itaxoldpt = 'TAX';

      if (oldNitpi == 0 && oldExcess == 0) {
        itaxold = 0;
        itaxoldpt = 'TAX';
      } else if (oldNitpi >= 0 && oldExcess == 0) {
        itaxold = oldNitpi;
        itaxoldpt = 'TAX';
      } else if (oldNitpi == 0 && oldExcess >= 0) {
        itaxold = oldExcess;
        itaxoldpt = 'EXCESS';
      }

      int newNitpi = int.tryParse(empNew['nitpi']?.toString() ?? '0') ?? 0;
      int newExcess = int.tryParse(empNew['ep']?.toString() ?? '0') ?? 0;

      int itaxnew = 0;
      String itaxnewpt = 'TAX';

      if (newNitpi == 0 && newExcess == 0) {
        itaxnew = 0;
        itaxnewpt = 'TAX';
      } else if (newNitpi >= 0 && newExcess == 0) {
        itaxnew = newNitpi;
        itaxnewpt = 'TAX';
      } else if (newNitpi == 0 && newExcess >= 0) {
        itaxnew = newExcess;
        itaxnewpt = 'EXCESS';
      }

      taxSheet.getRangeByIndex(rowIndex, 1).setValue(key);
      taxSheet.getRangeByIndex(rowIndex, 2).setValue(nameval);
      taxSheet.getRangeByIndex(rowIndex, 3).setValue(groupvalue);
      taxSheet.getRangeByIndex(rowIndex, 4).setValue(empNov['incometax'] ?? '');
      taxSheet.getRangeByIndex(rowIndex, 5).setValue(empDec['incometax'] ?? '');
      taxSheet.getRangeByIndex(rowIndex, 6).setValue(empJan['incometax'] ?? '');
      taxSheet.getRangeByIndex(rowIndex, 7).setValue(itaxold);
      taxSheet.getRangeByIndex(rowIndex, 8).setValue(itaxoldpt);
      taxSheet.getRangeByIndex(rowIndex, 9).setValue(itaxnew);
      taxSheet.getRangeByIndex(rowIndex, 10).setValue(itaxnewpt);

      rowIndex++;
      completed.value = i + 1;
    }

    completed.value = totalCount;

    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();
    workbook = null;

    if (kIsWeb) {
      AnchorElement(
          href:
              'data:application/octet-stream;charset=utf-16le;base64,${base64.encode(bytes)}')
        ..setAttribute('download', 'tax.xlsx')
        ..click();
    } else {
      final String path = (await getApplicationSupportDirectory()).path;
      final String fileName = '$path/tax.xlsx';
      final File file = File(fileName);
      await file.writeAsBytes(bytes, flush: true);
      final openResult = await OpenFile.open(fileName);
      if (openResult.type != ResultType.done) {
        debugPrint("OpenFile result: ${openResult.message}");
      }
    }

    closeProgressDialog();

    if (capturedContext != null && capturedContext.mounted) {
      showDialog(
        context: capturedContext,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: Color(0xFF059669), size: 24),
              SizedBox(width: 8),
              Text("Success"),
            ],
          ),
          content: const Text("Process Completed Successfully!"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  } catch (e) {
    closeProgressDialog();

    if (capturedContext != null && capturedContext.mounted) {
      showDialog(
        context: capturedContext,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Error"),
          content: Text("Failed: \n$e"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  } finally {
    workbook?.dispose();
    completed.dispose();
    currentName.dispose();
    _isExportingTaxExcel = false;
  }
}
