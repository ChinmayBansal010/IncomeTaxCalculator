import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:incometax/date_utils.dart';
import 'package:incometax/shared.dart';

class CustomMonthOtherEntry {
  String id;
  TextEditingController nameController;
  TextEditingController amountController;

  CustomMonthOtherEntry({
    required this.id,
    required String name,
    required String amount,
  })  : nameController = TextEditingController(text: name),
        amountController = TextEditingController(text: amount);

  void dispose() {
    nameController.dispose();
    amountController.dispose();
  }

  Map<String, String> toMap() => {
        'name': nameController.text.trim(),
        'amount': amountController.text.trim(),
      };
}

class MonthDataPage extends StatefulWidget {
  final String biometricId;
  final String shortMonth;
  final String longMonth;

  const MonthDataPage({
    required this.biometricId,
    required this.shortMonth,
    required this.longMonth,
    super.key,
  });

  @override
  State<MonthDataPage> createState() => _MonthDataPageState();
}

class _FormFieldSpec {
  final String fieldKey;
  final TextEditingController controller;
  final Widget widget;
  _FormFieldSpec(
      {required this.fieldKey, required this.controller, required this.widget});
}

class _MonthDataPageState extends State<MonthDataPage>
    with SingleTickerProviderStateMixin {
  final Map<String, FocusNode> _focusNodes = {};

  FocusNode _getFocusNode(String key) {
    return _focusNodes.putIfAbsent(key, () => FocusNode());
  }

  final TextEditingController biometricidController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController bpController = TextEditingController();
  final TextEditingController daController = TextEditingController();
  final TextEditingController hraController = TextEditingController();
  final TextEditingController npaController = TextEditingController();
  final TextEditingController splpayController = TextEditingController();
  final TextEditingController convController = TextEditingController();
  final TextEditingController pgController = TextEditingController();
  final TextEditingController annualController = TextEditingController();
  final TextEditingController uniformController = TextEditingController();
  final TextEditingController nursingController = TextEditingController();
  final TextEditingController taController = TextEditingController();
  final TextEditingController daontaController = TextEditingController();
  final TextEditingController medicalController = TextEditingController();
  final TextEditingController dirtController = TextEditingController();
  final TextEditingController washingController = TextEditingController();
  final TextEditingController tbController = TextEditingController();
  final TextEditingController nightController = TextEditingController();
  final TextEditingController driveController = TextEditingController();
  final TextEditingController cycleController = TextEditingController();
  final TextEditingController pcaController = TextEditingController();
  final TextEditingController otController = TextEditingController();
  final TextEditingController daext1Controller = TextEditingController();
  final TextEditingController daext2Controller = TextEditingController();
  final TextEditingController daext3Controller = TextEditingController();
  final TextEditingController daext4Controller = TextEditingController();
  final TextEditingController grossController = TextEditingController();
  final TextEditingController incometaxController = TextEditingController();
  final TextEditingController gisController = TextEditingController();
  final TextEditingController gpfController = TextEditingController();
  final TextEditingController npsController = TextEditingController();
  final TextEditingController epfController = TextEditingController();
  final TextEditingController esiController = TextEditingController();
  final TextEditingController slfController = TextEditingController();
  final TextEditingController societyController = TextEditingController();
  final TextEditingController recoveryController = TextEditingController();
  final TextEditingController wfController = TextEditingController();
  final TextEditingController medController = TextEditingController();
  final TextEditingController waterController = TextEditingController();
  final TextEditingController otherController = TextEditingController();

  List<CustomMonthOtherEntry> otherCustomEntries = [];
  List<CustomMonthOtherEntry> daextCustomEntries = [];
  final TextEditingController ddext1Controller = TextEditingController();
  final TextEditingController ddext2Controller = TextEditingController();
  final TextEditingController ddext3Controller = TextEditingController();
  final TextEditingController ddext4Controller = TextEditingController();
  final TextEditingController totaldedController = TextEditingController();
  final TextEditingController netsalaryController = TextEditingController();

  bool dachk = false;
  bool hrachk = false;
  bool tachk = false;
  bool npachk = false;
  bool gpfchk = false;
  bool npschk = false;
  bool epfchk = false;
  bool esichk = false;

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  Map<String, dynamic> monthData = {};
  Map<dynamic, dynamic> percentageData = {};
  String mIncrement = '';
  String dRetierment = '';
  bool isLoading = true;
  String errorMessage = '';

  bool isGpfChecked = false;
  bool isNpsChecked = false;
  bool isEpfChecked = false;
  bool isEsiChecked = false;

  Set<String> manualOverrides = {};
  Set<String> dirtyManualFields = {};
  bool isBpChanged = false;
  bool isTaChanged = false;

  static const Map<String, String> _autoCalculatedFieldLabels = {
    'npa': 'NPA',
    'da': 'DA',
    'hra': 'HRA',
    'daonta': 'DA ON TA',
    'nps': 'NPS',
    'esi': 'ESI',
    'epf': 'EPF',
  };

  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    fetchMonthData();
  }

  void _setInitialValue() {
    isBpChanged = false;
    isTaChanged = false;
    dirtyManualFields.clear();
    manualOverrides.clear();
    if (monthData['manual_overrides'] != null) {
      if (monthData['manual_overrides'] is Map) {
        (monthData['manual_overrides'] as Map).forEach((k, v) {
          if (v == true || v == '1' || v == 1 || v == 'true') {
            manualOverrides.add(k.toString());
          }
        });
      } else if (monthData['manual_overrides'] is List) {
        for (var item in (monthData['manual_overrides'] as List)) {
          manualOverrides.add(item.toString());
        }
      } else if (monthData['manual_overrides'] is String) {
        manualOverrides = (monthData['manual_overrides'] as String)
            .split(',')
            .where((s) => s.isNotEmpty)
            .toSet();
      }
    }
    biometricidController.text = monthData['biometricid']?.toString() ?? '';
    nameController.text = monthData['name']?.toString() ?? '';
    designationController.text = monthData['designation']?.toString() ?? '';
    bpController.text = monthData['bp']?.toString() ?? '';
    daController.text = monthData['da']?.toString() ?? '';
    hraController.text = monthData['hra']?.toString() ?? '';
    npaController.text = monthData['npa']?.toString() ?? '';
    splpayController.text = monthData['splpay']?.toString() ?? '';
    convController.text = monthData['conv']?.toString() ?? '';
    pgController.text = monthData['pg']?.toString() ?? '';
    annualController.text = monthData['annual']?.toString() ?? '';
    uniformController.text = monthData['uniform']?.toString() ?? '';
    nursingController.text = monthData['nursing']?.toString() ?? '';
    taController.text = monthData['ta']?.toString() ?? '';
    daontaController.text = monthData['daonta']?.toString() ?? '';
    medicalController.text = monthData['medical']?.toString() ?? '';
    dirtController.text = monthData['dirt']?.toString() ?? '';
    washingController.text = monthData['washing']?.toString() ?? '';
    tbController.text = monthData['tb']?.toString() ?? '';
    nightController.text = monthData['night']?.toString() ?? '';
    driveController.text = monthData['drive']?.toString() ?? '';
    cycleController.text = monthData['cycle']?.toString() ?? '';
    pcaController.text = monthData['pca']?.toString() ?? '';
    otController.text =
        (monthData['ot'] == null || monthData['ot'].toString().isEmpty)
            ? '0'
            : monthData['ot'].toString();
    daext1Controller.text = monthData['daext1']?.toString() ?? '';
    daext2Controller.text = monthData['daext2']?.toString() ?? '';
    daext3Controller.text = monthData['daext3']?.toString() ?? '';
    daext4Controller.text = monthData['daext4']?.toString() ?? '';
    grossController.text = monthData['gross']?.toString() ?? '';
    if (isRetirementMonth) {
      incometaxController.text = '0';
      monthData['incometax'] = '0';
    } else {
      incometaxController.text = monthData['incometax']?.toString() ?? '';
    }
    gisController.text = monthData['gis']?.toString() ?? '';
    gpfController.text = monthData['gpf']?.toString() ?? '';
    npsController.text = monthData['nps']?.toString() ?? '';
    epfController.text = monthData['epf']?.toString() ?? '';
    esiController.text = monthData['esi']?.toString() ?? '';
    slfController.text = monthData['slf']?.toString() ?? '';
    societyController.text = monthData['society']?.toString() ?? '';
    recoveryController.text = monthData['recovery']?.toString() ?? '';
    wfController.text = monthData['wf']?.toString() ?? '';
    medController.text = monthData['med']?.toString() ?? '';
    waterController.text = monthData['water']?.toString() ?? '';

    for (var entry in otherCustomEntries) {
      entry.dispose();
    }
    otherCustomEntries.clear();
    if (monthData['othercustom'] != null && monthData['othercustom'] is List) {
      for (var item in monthData['othercustom']) {
        if (item is Map) {
          otherCustomEntries.add(CustomMonthOtherEntry(
            id: DateTime.now().microsecondsSinceEpoch.toString() +
                UniqueKey().toString(),
            name: item['name']?.toString() ?? '',
            amount: item['amount']?.toString() ?? '0',
          ));
        }
      }
    }
    otherController.text = monthData['other']?.toString() ?? '';
    if (otherCustomEntries.isNotEmpty) {
      _recalculateOtherTotal();
    }

    for (var entry in daextCustomEntries) {
      entry.dispose();
    }
    daextCustomEntries.clear();
    if (monthData['daextcustom'] != null && monthData['daextcustom'] is List) {
      for (var item in monthData['daextcustom']) {
        if (item is Map) {
          daextCustomEntries.add(CustomMonthOtherEntry(
            id: DateTime.now().microsecondsSinceEpoch.toString() +
                UniqueKey().toString(),
            name: item['name']?.toString() ?? '',
            amount: item['amount']?.toString() ?? '0',
          ));
        }
      }
    }
    daext1Controller.text = monthData['daext1']?.toString() ?? '';
    if (daextCustomEntries.isNotEmpty) {
      _recalculateDaextTotal();
    }

    ddext1Controller.text = monthData['ddext1']?.toString() ?? '';
    ddext2Controller.text = monthData['ddext2']?.toString() ?? '';
    ddext3Controller.text = monthData['ddext3']?.toString() ?? '';
    ddext4Controller.text = monthData['ddext4']?.toString() ?? '';
    totaldedController.text = monthData['totalded']?.toString() ?? '';
    netsalaryController.text = monthData['netsalary']?.toString() ?? '';

    dachk = monthData['dap']?.toString() == '1';
    hrachk = monthData['hrap']?.toString() == '1';
    tachk = monthData['tap']?.toString() == '1';
    npachk = monthData['npap']?.toString() == '1';
    gpfchk = monthData['gpfchk']?.toString() == '1';
    npschk = monthData['npschk']?.toString() == '1';
    epfchk = monthData['epfchk']?.toString() == '1';
    esichk = monthData['esichk']?.toString() == '1';

    isGpfChecked = monthData['gpfchk']?.toString() == '1';
    isNpsChecked = monthData['npschk']?.toString() == '1';
    isEpfChecked = monthData['epfchk']?.toString() == '1';
    isEsiChecked = monthData['esichk']?.toString() == '1';
  }

  @override
  void dispose() {
    _focusNodes.forEach((_, node) => node.dispose());
    _focusNodes.clear();
    _entranceController.dispose();
    biometricidController.dispose();
    nameController.dispose();
    designationController.dispose();
    bpController.dispose();
    daController.dispose();
    hraController.dispose();
    npaController.dispose();
    splpayController.dispose();
    convController.dispose();
    pgController.dispose();
    annualController.dispose();
    uniformController.dispose();
    nursingController.dispose();
    taController.dispose();
    daontaController.dispose();
    medicalController.dispose();
    dirtController.dispose();
    washingController.dispose();
    tbController.dispose();
    nightController.dispose();
    driveController.dispose();
    cycleController.dispose();
    pcaController.dispose();
    otController.dispose();
    daext1Controller.dispose();
    daext2Controller.dispose();
    daext3Controller.dispose();
    daext4Controller.dispose();
    grossController.dispose();
    incometaxController.dispose();
    gisController.dispose();
    gpfController.dispose();
    npsController.dispose();
    epfController.dispose();
    esiController.dispose();
    slfController.dispose();
    societyController.dispose();
    recoveryController.dispose();
    wfController.dispose();
    medController.dispose();
    waterController.dispose();
    otherController.dispose();
    for (var entry in daextCustomEntries) {
      entry.dispose();
    }
    daextCustomEntries.clear();
    for (var entry in otherCustomEntries) {
      entry.dispose();
    }
    otherCustomEntries.clear();
    ddext1Controller.dispose();
    ddext2Controller.dispose();
    ddext3Controller.dispose();
    ddext4Controller.dispose();
    totaldedController.dispose();
    netsalaryController.dispose();
    super.dispose();
  }

  void _recalculateOtherTotal() {
    double total = 0;
    for (var entry in otherCustomEntries) {
      total += double.tryParse(entry.amountController.text.trim()) ?? 0;
    }
    final intTotal = total.round();
    if (mounted) {
      setState(() {
        otherController.text = intTotal.toString();
        monthData['other'] = intTotal.toString();
      });
    }
  }

  void _recalculateDaextTotal() {
    double total = 0;
    for (var entry in daextCustomEntries) {
      total += double.tryParse(entry.amountController.text.trim()) ?? 0;
    }
    final intTotal = total.round();
    if (mounted) {
      setState(() {
        daext1Controller.text = intTotal.toString();
        monthData['daext1'] = intTotal.toString();
      });
      _onFieldChanged('daext1', intTotal.toString());
    }
  }

  void _showCustomOtherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isMobile = MediaQuery.of(context).size.width < 600;
            double currentTotal = 0;
            for (var entry in otherCustomEntries) {
              currentTotal +=
                  double.tryParse(entry.amountController.text.trim()) ?? 0;
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: const [
                  Icon(Icons.playlist_add_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Custom Other Allowances / Deductions",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: isMobile ? double.infinity : 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (otherCustomEntries.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "No custom fields added yet. Click '+ Add Custom Field' below.",
                            style: TextStyle(
                                color: Color(0xFF64748B), fontSize: 13),
                          ),
                        )
                      else
                        ...otherCustomEntries.asMap().entries.map((itemMap) {
                          final idx = itemMap.key;
                          final entry = itemMap.value;
                          if (isMobile) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12.0),
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: entry.nameController,
                                          decoration: InputDecoration(
                                            labelText: "Field Name",
                                            hintText: "Enter deduction name",
                                            isDense: true,
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                          ),
                                          onChanged: (_) {
                                            setDialogState(() {});
                                            _recalculateOtherTotal();
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Color(0xFFEF4444)),
                                        tooltip: "Delete Entry",
                                        onPressed: () {
                                          setDialogState(() {
                                            entry.dispose();
                                            otherCustomEntries.removeAt(idx);
                                          });
                                          _recalculateOtherTotal();
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: entry.amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: "Amount",
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white,
                                      prefixText: "₹ ",
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onTap: () {
                                      if (entry.amountController.text == '0') {
                                        entry.amountController.text = '';
                                        setDialogState(() {});
                                        _recalculateOtherTotal();
                                      }
                                    },
                                    onChanged: (value) {
                                      String newValue = value;
                                      if (newValue.length > 1 &&
                                          newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(
                                            RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text !=
                                          newValue) {
                                        final cursorPosition =
                                            TextSelection.collapsed(
                                                offset: newValue.length);
                                        entry.amountController.value =
                                            TextEditingValue(
                                          text: newValue,
                                          selection: cursorPosition,
                                        );
                                      }
                                      setDialogState(() {});
                                      _recalculateOtherTotal();
                                    },
                                  ),
                                ],
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: entry.nameController,
                                    decoration: InputDecoration(
                                      labelText: "Field Name",
                                      isDense: true,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onChanged: (_) {
                                      setDialogState(() {});
                                      _recalculateOtherTotal();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: entry.amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: "Amount",
                                      isDense: true,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onTap: () {
                                      if (entry.amountController.text == '0') {
                                        entry.amountController.text = '';
                                        setDialogState(() {});
                                        _recalculateOtherTotal();
                                      }
                                    },
                                    onChanged: (value) {
                                      String newValue = value;
                                      if (newValue.length > 1 &&
                                          newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(
                                            RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text !=
                                          newValue) {
                                        final cursorPosition =
                                            TextSelection.collapsed(
                                                offset: newValue.length);
                                        entry.amountController.value =
                                            TextEditingValue(
                                          text: newValue,
                                          selection: cursorPosition,
                                        );
                                      }
                                      setDialogState(() {});
                                      _recalculateOtherTotal();
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: Color(0xFFEF4444)),
                                  onPressed: () {
                                    setDialogState(() {
                                      entry.dispose();
                                      otherCustomEntries.removeAt(idx);
                                    });
                                    _recalculateOtherTotal();
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFF6FF),
                          foregroundColor: const Color(0xFF2563EB),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          setDialogState(() {
                            otherCustomEntries.add(
                              CustomMonthOtherEntry(
                                id: DateTime.now()
                                        .microsecondsSinceEpoch
                                        .toString() +
                                    UniqueKey().toString(),
                                name: '',
                                amount: '0',
                              ),
                            );
                          });
                          _recalculateOtherTotal();
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text("Add Custom Field"),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total Other Amount:",
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(
                              "₹ ${currentTotal == currentTotal.roundToDouble() ? currentTotal.round() : currentTotal}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2563EB),
                                  fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Done",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCustomDaextDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isMobile = MediaQuery.of(context).size.width < 600;
            double currentTotal = 0;
            for (var entry in daextCustomEntries) {
              currentTotal +=
                  double.tryParse(entry.amountController.text.trim()) ?? 0;
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: const [
                  Icon(Icons.playlist_add_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Custom Other Allowances",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: isMobile ? double.infinity : 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (daextCustomEntries.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "No custom fields added yet. Click '+ Add Custom Field' below.",
                            style: TextStyle(
                                color: Color(0xFF64748B), fontSize: 13),
                          ),
                        )
                      else
                        ...daextCustomEntries.asMap().entries.map((itemMap) {
                          final idx = itemMap.key;
                          final entry = itemMap.value;
                          if (isMobile) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12.0),
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: entry.nameController,
                                          decoration: InputDecoration(
                                            labelText: "Field Name",
                                            hintText: "Enter allowance name",
                                            isDense: true,
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                          ),
                                          onChanged: (_) {
                                            setDialogState(() {});
                                            _recalculateDaextTotal();
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Color(0xFFEF4444)),
                                        tooltip: "Delete Entry",
                                        onPressed: () {
                                          setDialogState(() {
                                            entry.dispose();
                                            daextCustomEntries.removeAt(idx);
                                          });
                                          _recalculateDaextTotal();
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: entry.amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: "Amount",
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white,
                                      prefixText: "₹ ",
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onTap: () {
                                      if (entry.amountController.text == '0') {
                                        entry.amountController.text = '';
                                        setDialogState(() {});
                                        _recalculateDaextTotal();
                                      }
                                    },
                                    onChanged: (value) {
                                      String newValue = value;
                                      if (newValue.length > 1 &&
                                          newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(
                                            RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text !=
                                          newValue) {
                                        final cursorPosition =
                                            TextSelection.collapsed(
                                                offset: newValue.length);
                                        entry.amountController.value =
                                            TextEditingValue(
                                          text: newValue,
                                          selection: cursorPosition,
                                        );
                                      }
                                      setDialogState(() {});
                                      _recalculateDaextTotal();
                                    },
                                  ),
                                ],
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: entry.nameController,
                                    decoration: InputDecoration(
                                      labelText: "Field Name",
                                      isDense: true,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onChanged: (_) {
                                      setDialogState(() {});
                                      _recalculateDaextTotal();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: entry.amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: "Amount",
                                      isDense: true,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    onTap: () {
                                      if (entry.amountController.text == '0') {
                                        entry.amountController.text = '';
                                        setDialogState(() {});
                                        _recalculateDaextTotal();
                                      }
                                    },
                                    onChanged: (value) {
                                      String newValue = value;
                                      if (newValue.length > 1 &&
                                          newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(
                                            RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text !=
                                          newValue) {
                                        final cursorPosition =
                                            TextSelection.collapsed(
                                                offset: newValue.length);
                                        entry.amountController.value =
                                            TextEditingValue(
                                          text: newValue,
                                          selection: cursorPosition,
                                        );
                                      }
                                      setDialogState(() {});
                                      _recalculateDaextTotal();
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: Color(0xFFEF4444)),
                                  onPressed: () {
                                    setDialogState(() {
                                      entry.dispose();
                                      daextCustomEntries.removeAt(idx);
                                    });
                                    _recalculateDaextTotal();
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFF6FF),
                          foregroundColor: const Color(0xFF2563EB),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          setDialogState(() {
                            daextCustomEntries.add(
                              CustomMonthOtherEntry(
                                id: DateTime.now()
                                        .microsecondsSinceEpoch
                                        .toString() +
                                    UniqueKey().toString(),
                                name: '',
                                amount: '0',
                              ),
                            );
                          });
                          _recalculateDaextTotal();
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text("Add Custom Field"),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total Other Allowance Amount:",
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(
                              "₹ ${currentTotal == currentTotal.roundToDouble() ? currentTotal.round() : currentTotal}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2563EB),
                                  fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Done",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> fetchMonthData() async {
    try {
      await fetchRetierment();
      DatabaseReference monthRef = _dbRef
          .child(sharedData.userPlace)
          .child('monthdata')
          .child(widget.shortMonth)
          .child(widget.biometricId);
      DatabaseEvent event = await monthRef.once();
      DataSnapshot snapshot = event.snapshot;

      if (snapshot.exists) {
        setState(() {
          monthData = Map<String, dynamic>.from(snapshot.value as Map);
          isLoading = false;
          _setInitialValue();
        });
        _entranceController.forward();
      } else {
        setState(() {
          errorMessage = 'No data available for ${widget.shortMonth}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching data: $e';
        isLoading = false;
      });
    }
  }

  Future<void> fetchIncrement() async {
    try {
      DatabaseReference incrementRef = _dbRef
          .child(sharedData.userPlace)
          .child('maindata')
          .child(widget.biometricId)
          .child('mincrement');
      DatabaseEvent event = await incrementRef.once();
      DataSnapshot snapshot = event.snapshot;
      if (snapshot.exists) {
        setState(() {
          mIncrement = snapshot.value.toString();
          isLoading = false;
        });
      } else {}
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching data: $e';
        isLoading = false;
      });
    }
  }

  Future<void> fetchRetierment() async {
    try {
      DatabaseReference retirementRef = _dbRef
          .child(sharedData.userPlace)
          .child('maindata')
          .child(widget.biometricId)
          .child('dort');
      DatabaseEvent event = await retirementRef.once();
      DataSnapshot snapshot = event.snapshot;
      if (snapshot.exists) {
        setState(() {
          dRetierment = snapshot.value.toString();
          isLoading = false;
        });
      } else {}
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching data: $e';
        isLoading = false;
      });
    }
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    final delay = (index * 0.1).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    IconData icon,
    List<Widget> children, {
    bool isGrid = true,
    int? forceCrossAxisCount,
    String? expandableTitle,
    List<Widget>? expandableChildren,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
          clipBehavior: Clip.antiAlias,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF64748B).withValues(alpha: 0.06),
                  blurRadius: isMobile ? 10 : 20,
                  offset: Offset(0, isMobile ? 4 : 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 24,
                    vertical: isMobile ? 10 : 20,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(isMobile ? 14 : 22),
                      topRight: Radius.circular(isMobile ? 14 : 22),
                    ),
                    border: const Border(
                        bottom:
                            BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isMobile ? 6 : 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius:
                              BorderRadius.circular(isMobile ? 8 : 12),
                          border: Border.all(
                              color: const Color(0xFFDBEAFE), width: 1.5),
                        ),
                        child: Icon(icon,
                            color: const Color(0xFF2563EB),
                            size: isMobile ? 18 : 22),
                      ),
                      SizedBox(width: isMobile ? 10 : 16),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: isMobile ? 15 : 18,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (children.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.all(isMobile ? 10 : 24),
                    child: isGrid
                        ? LayoutBuilder(
                            builder: (context, innerConstraints) {
                              int crossAxisCount = forceCrossAxisCount ??
                                  (innerConstraints.maxWidth > 800 ? 3 : 2);
                              double spacing = isMobile ? 8.0 : 20.0;
                              double runSpacing = isMobile ? 10.0 : 24.0;
                              double itemWidth = (innerConstraints.maxWidth -
                                      ((crossAxisCount - 1) * spacing)) /
                                  crossAxisCount;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: runSpacing,
                                children: children
                                    .map<Widget>((child) => SizedBox(
                                        width: itemWidth, child: child))
                                    .toList(),
                              );
                            },
                          )
                        : Wrap(
                            spacing: isMobile ? 8.0 : 16.0,
                            runSpacing: isMobile ? 8.0 : 16.0,
                            children: children,
                          ),
                  ),
                if (expandableChildren != null &&
                    expandableChildren.isNotEmpty) ...[
                  if (children.isNotEmpty)
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  Material(
                    color: Colors.transparent,
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 12 : 24,
                          vertical: isMobile ? 2 : 6,
                        ),
                        childrenPadding: EdgeInsets.fromLTRB(
                          isMobile ? 10 : 24,
                          0,
                          isMobile ? 10 : 24,
                          isMobile ? 12 : 24,
                        ),
                        title: Row(
                          children: [
                            Text(
                              expandableTitle ?? "Other Deductions",
                              style: TextStyle(
                                fontSize: isMobile ? 13 : 15,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Text(
                                '${expandableChildren.length}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        children: [
                          isGrid
                              ? LayoutBuilder(
                                  builder: (context, innerConstraints) {
                                    int crossAxisCount = forceCrossAxisCount ??
                                        (innerConstraints.maxWidth > 800
                                            ? 3
                                            : 2);
                                    double spacing = isMobile ? 8.0 : 20.0;
                                    double runSpacing = isMobile ? 10.0 : 24.0;
                                    double itemWidth = (innerConstraints
                                                .maxWidth -
                                            ((crossAxisCount - 1) * spacing)) /
                                        crossAxisCount;

                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: runSpacing,
                                      children: expandableChildren
                                          .map<Widget>((child) => SizedBox(
                                              width: itemWidth, child: child))
                                          .toList(),
                                    );
                                  },
                                )
                              : Wrap(
                                  spacing: isMobile ? 8.0 : 16.0,
                                  runSpacing: isMobile ? 8.0 : 16.0,
                                  children: expandableChildren,
                                ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildToggleCard(
      String label, bool value, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: value ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: value ? const Color(0xFF3B82F6) : const Color(0xFFCBD5E1),
            width: 1.5,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize
              .min, // This keeps the card width matching its content
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? const Color(0xFF2563EB) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      value ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                  width: 2,
                ),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color:
                    value ? const Color(0xFF1E3A8A) : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxInputField({
    Key? key,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isChecked,
    required ValueChanged<bool?> onChanged,
    required ValueChanged<String> onFieldChanged,
    FocusNode? focusNode,
  }) {
    return LayoutBuilder(
      key: key,
      builder: (context, constraints) {
        final isMobile = MediaQuery.of(context).size.width < 600;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: isMobile ? 12 : 21),
                Padding(
                  padding: EdgeInsets.only(
                    top: isMobile ? 8.0 : 16.0,
                    right: isMobile ? 4.0 : 12.0,
                  ),
                  child: SizedBox(
                    width: isMobile ? 18 : 24,
                    height: isMobile ? 18 : 24,
                    child: Checkbox(
                      value: isChecked,
                      activeColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(isMobile ? 4 : 6)),
                      side: const BorderSide(
                          color: Color(0xFF94A3B8), width: 1.5),
                      onChanged: onChanged,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: AnimatedInputField(
                key: key,
                label: label,
                controller: controller,
                icon: icon,
                keyboardType: TextInputType.number,
                enabled: isChecked,
                onChanged: onFieldChanged,
                focusNode: focusNode,
              ),
            ),
          ],
        );
      },
    );
  }

  void _onFieldChanged(String key, String value) {
    if (key == 'incometax' && isRetirementMonth) {
      if (value.trim().isNotEmpty && value.trim() != '0') {
        incometaxController.text = '0';
        monthData['incometax'] = '0';
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Restricted Field"),
            content: Text(
                "Income Tax entry is not allowed for the employee's retirement month (${widget.longMonth})."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
        );
        return;
      }
    }
    setState(() {
      monthData[key] = value;
    });
  }

  void _onAutoCalculatedFieldChanged(String key, String value) {
    setState(() {
      monthData[key] = value;
      dirtyManualFields.add(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(fontSize: 18, color: Colors.black87),
                  ),
                )
              : Stack(
                  children: [
                    Container(
                      height: 240,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -60,
                            right: -60,
                            child: Container(
                              height: 250,
                              width: 250,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -80,
                            left: -40,
                            child: Container(
                              height: 200,
                              width: 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.2)),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.arrow_back_rounded,
                                        color: Colors.white),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    tooltip: 'Go Back',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.2)),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.home_rounded,
                                        color: Colors.white),
                                    onPressed: () => Navigator.of(context)
                                        .popUntil((route) => route.isFirst),
                                    tooltip: 'Home Dashboard',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${widget.longMonth.toUpperCase()} DATA",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "ID: ${widget.biometricId} - ${monthData['name'] ?? ''}",
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1200),
                                child: ListView(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 8, 16, 120),
                                  physics: const BouncingScrollPhysics(),
                                  children: [
                                    _buildAnimatedSection(
                                      0,
                                      _buildSectionCard(
                                        "Employee Information",
                                        Icons.badge_rounded,
                                        [
                                          AnimatedInputField(
                                            label: "BIOMETRIC ID",
                                            controller: biometricidController,
                                            icon: Icons.fingerprint_rounded,
                                            readOnly: true, // Field Disabled
                                          ),
                                          AnimatedInputField(
                                            label: "NAME",
                                            controller: nameController,
                                            icon: Icons.person_outline_rounded,
                                            readOnly: true, // Field Disabled
                                          ),
                                          AnimatedInputField(
                                            label: "DESIGNATION",
                                            controller: designationController,
                                            icon: Icons.work_outline_rounded,
                                            readOnly: true, // Field Disabled
                                          ),
                                        ],
                                        forceCrossAxisCount: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    _buildAnimatedSection(
                                      1,
                                      _buildSectionCard(
                                        "Percentage Variables",
                                        Icons.percent_rounded,
                                        [
                                          _buildToggleCard("DA", dachk, (val) {
                                            setState(() {
                                              dachk = val;
                                              monthData['dap'] =
                                                  val ? '1' : '0';
                                              if (!val) {
                                                manualOverrides.remove('da');
                                              }
                                            });
                                          }),
                                          _buildToggleCard("HRA", hrachk,
                                              (val) {
                                            setState(() {
                                              hrachk = val;
                                              monthData['hrap'] =
                                                  val ? '1' : '0';
                                              if (!val) {
                                                manualOverrides.remove('hra');
                                              }
                                            });
                                          }),
                                          _buildToggleCard("TA", tachk, (val) {
                                            setState(() {
                                              tachk = val;
                                              monthData['tap'] =
                                                  val ? '1' : '0';
                                              if (!val) {
                                                manualOverrides
                                                    .remove('daonta');
                                              }
                                            });
                                          }),
                                          _buildToggleCard("NPA", npachk,
                                              (val) {
                                            setState(() {
                                              npachk = val;
                                              monthData['npap'] =
                                                  val ? '1' : '0';
                                              if (!val) {
                                                manualOverrides.remove('npa');
                                              }
                                            });
                                          }),
                                        ],
                                        isGrid:
                                            false, // Forces the Wrap layout to shrink toggles
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Builder(
                                      builder: (context) {
                                        final allowanceSpecs = [
                                          _FormFieldSpec(
                                              fieldKey: 'bp',
                                              controller: bpController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_bp'),
                                                  label: "BP",
                                                  controller: bpController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('bp'),
                                                  onChanged: (val) {
                                                    _onFieldChanged('bp', val);
                                                    isBpChanged = true;
                                                  })),
                                          _FormFieldSpec(
                                              fieldKey: 'da',
                                              controller: daController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_da'),
                                                  label: "DA",
                                                  controller: daController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('da'),
                                                  onChanged: (val) =>
                                                      _onAutoCalculatedFieldChanged(
                                                          'da', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'hra',
                                              controller: hraController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_hra'),
                                                  label: "HRA",
                                                  controller: hraController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('hra'),
                                                  onChanged: (val) =>
                                                      _onAutoCalculatedFieldChanged(
                                                          'hra', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'npa',
                                              controller: npaController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_npa'),
                                                  label: "NPA",
                                                  controller: npaController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('npa'),
                                                  onChanged: (val) =>
                                                      _onAutoCalculatedFieldChanged(
                                                          'npa', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'splpay',
                                              controller: splpayController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_splpay'),
                                                  label: "SPECIAL PAY",
                                                  controller: splpayController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('splpay'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'splpay', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'conv',
                                              controller: convController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_conv'),
                                                  label: "CONVEYANCE",
                                                  controller: convController,
                                                  icon: Icons
                                                      .directions_car_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('conv'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'conv', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'pg',
                                              controller: pgController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_pg'),
                                                  label: "PG",
                                                  controller: pgController,
                                                  icon: Icons.school_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('pg'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'pg', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'annual',
                                              controller: annualController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_annual'),
                                                  label: "ANNUAL",
                                                  controller: annualController,
                                                  icon: Icons.event_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('annual'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'annual', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'uniform',
                                              controller: uniformController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_uniform'),
                                                  label: "UNIFORM",
                                                  controller: uniformController,
                                                  icon: Icons.checkroom_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('uniform'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'uniform', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'nursing',
                                              controller: nursingController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_nursing'),
                                                  label: "NURSING",
                                                  controller: nursingController,
                                                  icon: Icons
                                                      .local_hospital_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('nursing'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'nursing', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'ta',
                                              controller: taController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_ta'),
                                                  label: "TA",
                                                  controller: taController,
                                                  icon: Icons
                                                      .flight_takeoff_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('ta'),
                                                  onChanged: (val) {
                                                    _onFieldChanged('ta', val);
                                                    isTaChanged = true;
                                                  })),
                                          _FormFieldSpec(
                                              fieldKey: 'daonta',
                                              controller: daontaController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_daonta'),
                                                  label: "DA ON TA",
                                                  controller: daontaController,
                                                  icon: Icons
                                                      .currency_rupee_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('daonta'),
                                                  onChanged: (val) =>
                                                      _onAutoCalculatedFieldChanged(
                                                          'daonta', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'medical',
                                              controller: medicalController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_medical'),
                                                  label: "MEDICAL",
                                                  controller: medicalController,
                                                  icon: Icons
                                                      .medical_services_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('medical'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'medical', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'dirt',
                                              controller: dirtController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_dirt'),
                                                  label: "DIRT",
                                                  controller: dirtController,
                                                  icon: Icons
                                                      .cleaning_services_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('dirt'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'dirt', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'washing',
                                              controller: washingController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_washing'),
                                                  label: "WASHING",
                                                  controller: washingController,
                                                  icon: Icons
                                                      .local_laundry_service_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('washing'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'washing', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'tb',
                                              controller: tbController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_tb'),
                                                  label: "TB",
                                                  controller: tbController,
                                                  icon: Icons.sick_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('tb'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'tb', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'night',
                                              controller: nightController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_night'),
                                                  label: "NIGHT",
                                                  controller: nightController,
                                                  icon:
                                                      Icons.nights_stay_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('night'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'night', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'drive',
                                              controller: driveController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_drive'),
                                                  label: "CONTINGENCY",
                                                  controller: driveController,
                                                  icon: Icons.warning_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('drive'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'drive', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'cycle',
                                              controller: cycleController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_cycle'),
                                                  label: "CYCLE",
                                                  controller: cycleController,
                                                  icon:
                                                      Icons.pedal_bike_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('cycle'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'cycle', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'pca',
                                              controller: pcaController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_pca'),
                                                  label: "PCA",
                                                  controller: pcaController,
                                                  icon: Icons.computer_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('pca'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'pca', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'ot',
                                              controller: otController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_ot'),
                                                  label: "OT",
                                                  controller: otController,
                                                  icon: Icons.computer_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('ot'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'ot', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'daext1',
                                              controller: daext1Controller,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_daext1'),
                                                  label: "OTHER ALLOWANCE",
                                                  controller: daext1Controller,
                                                  icon:
                                                      Icons.more_horiz_rounded,
                                                  readOnly: true,
                                                  onTap: () =>
                                                      _showCustomDaextDialog(
                                                          context),
                                                  suffixIcon: IconButton(
                                                      icon: const Icon(
                                                          Icons
                                                              .playlist_add_rounded,
                                                          color: Color(
                                                              0xFF2563EB)),
                                                      tooltip:
                                                          "Manage Custom Other Allowances",
                                                      onPressed: () =>
                                                          _showCustomDaextDialog(
                                                              context)),
                                                  focusNode:
                                                      _getFocusNode('daext1'))),
                                        ];

                                        return _buildAnimatedSection(
                                          2,
                                          _buildSectionCard(
                                            "Details of Allowance",
                                            Icons
                                                .account_balance_wallet_rounded,
                                            allowanceSpecs
                                                .map((spec) => spec.widget)
                                                .toList(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    _buildAnimatedSection(
                                      3,
                                      _buildSectionCard(
                                        "Gross Summary",
                                        Icons.payments_rounded,
                                        [
                                          AnimatedInputField(
                                            key: const ValueKey('field_gross'),
                                            label: "GROSS SALARY",
                                            controller: grossController,
                                            icon: Icons.account_balance_rounded,
                                            keyboardType: TextInputType.number,
                                            readOnly: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Builder(
                                      builder: (context) {
                                        final deductionSpecs = [
                                          _FormFieldSpec(
                                            fieldKey: 'incometax',
                                            controller: incometaxController,
                                            widget: AnimatedInputField(
                                              key: const ValueKey(
                                                  'field_incometax'),
                                              label: isRetirementMonth
                                                  ? "INCOME TAX (RETIREMENT MONTH)"
                                                  : "INCOME TAX",
                                              controller: incometaxController,
                                              icon: Icons.request_quote_rounded,
                                              keyboardType:
                                                  TextInputType.number,
                                              readOnly: isRetirementMonth,
                                              focusNode:
                                                  _getFocusNode('incometax'),
                                              onTap: isRetirementMonth
                                                  ? () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (ctx) =>
                                                            AlertDialog(
                                                          shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          16)),
                                                          title: const Text(
                                                              "Restricted Field"),
                                                          content: Text(
                                                              "Income Tax entry is not allowed for the employee's retirement month (${widget.longMonth})."),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      ctx),
                                                              child: const Text(
                                                                  "OK"),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }
                                                  : null,
                                              onChanged: (val) =>
                                                  _onFieldChanged(
                                                      'incometax', val),
                                            ),
                                          ),
                                          _FormFieldSpec(
                                              fieldKey: 'gis',
                                              controller: gisController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_gis'),
                                                  label: "GIS",
                                                  controller: gisController,
                                                  icon: Icons.security_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('gis'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'gis', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'slf',
                                              controller: slfController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_slf'),
                                                  label: "SLF",
                                                  controller: slfController,
                                                  icon: Icons.savings_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('slf'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'slf', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'society',
                                              controller: societyController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_society'),
                                                  label: "SOCIETY",
                                                  controller: societyController,
                                                  icon: Icons.groups_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('society'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'society', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'recovery',
                                              controller: recoveryController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_recovery'),
                                                  label: "RECOVERY",
                                                  controller:
                                                      recoveryController,
                                                  icon: Icons.restore_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('recovery'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'recovery', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'wf',
                                              controller: wfController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_wf'),
                                                  label: "WIDOW WELFARE FUND",
                                                  controller: wfController,
                                                  icon: Icons
                                                      .volunteer_activism_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('wf'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'wf', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'med',
                                              controller: medController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_med'),
                                                  label: "MCD-EHS",
                                                  controller: medController,
                                                  icon: Icons
                                                      .health_and_safety_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('med'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'med', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'water',
                                              controller: waterController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_water'),
                                                  label: "WATER CHARGES",
                                                  controller: waterController,
                                                  icon:
                                                      Icons.water_drop_rounded,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  focusNode:
                                                      _getFocusNode('water'),
                                                  onChanged: (val) =>
                                                      _onFieldChanged(
                                                          'water', val))),
                                          _FormFieldSpec(
                                              fieldKey: 'other',
                                              controller: otherController,
                                              widget: AnimatedInputField(
                                                  key: const ValueKey(
                                                      'field_other'),
                                                  label: "OTHER",
                                                  controller: otherController,
                                                  icon:
                                                      Icons.more_horiz_rounded,
                                                  readOnly: true,
                                                  onTap: () =>
                                                      _showCustomOtherDialog(
                                                          context),
                                                  suffixIcon: IconButton(
                                                      icon: const Icon(
                                                          Icons
                                                              .playlist_add_rounded,
                                                          color: Color(
                                                              0xFF2563EB)),
                                                      tooltip:
                                                          "Manage Custom Other Entries",
                                                      onPressed: () =>
                                                          _showCustomOtherDialog(
                                                              context)),
                                                  focusNode:
                                                      _getFocusNode('other'))),
                                          _FormFieldSpec(
                                            fieldKey: 'gpf',
                                            controller: gpfController,
                                            widget: _buildCheckboxInputField(
                                              key: const ValueKey('field_gpf'),
                                              label: "GPF",
                                              controller: gpfController,
                                              icon: Icons.savings_rounded,
                                              isChecked: gpfchk,
                                              focusNode: _getFocusNode('gpf'),
                                              onChanged: (val) {
                                                setState(() {
                                                  gpfchk = val!;
                                                  isGpfChecked = val;
                                                  gpfController.text = val
                                                      ? monthData['gpf'] ?? '0'
                                                      : '0';
                                                  monthData['gpfchk'] =
                                                      val ? '1' : '0';
                                                });
                                              },
                                              onFieldChanged: (val) =>
                                                  _onFieldChanged('gpf', val),
                                            ),
                                          ),
                                          _FormFieldSpec(
                                            fieldKey: 'nps',
                                            controller: npsController,
                                            widget: _buildCheckboxInputField(
                                              key: const ValueKey('field_nps'),
                                              label: "NPS",
                                              controller: npsController,
                                              icon:
                                                  Icons.account_balance_rounded,
                                              isChecked: npschk,
                                              focusNode: _getFocusNode('nps'),
                                              onChanged: (val) {
                                                setState(() {
                                                  npschk = val!;
                                                  isNpsChecked = val;
                                                  npsController.text = val
                                                      ? monthData['nps'] ?? '0'
                                                      : '0';
                                                  monthData['npschk'] =
                                                      val ? '1' : '0';
                                                  if (!val) {
                                                    manualOverrides
                                                        .remove('nps');
                                                    dirtyManualFields
                                                        .remove('nps');
                                                  }
                                                });
                                              },
                                              onFieldChanged: (val) =>
                                                  _onAutoCalculatedFieldChanged(
                                                      'nps', val),
                                            ),
                                          ),
                                          _FormFieldSpec(
                                            fieldKey: 'epf',
                                            controller: epfController,
                                            widget: _buildCheckboxInputField(
                                              key: const ValueKey('field_epf'),
                                              label: "EPF",
                                              controller: epfController,
                                              icon: Icons
                                                  .account_balance_wallet_rounded,
                                              isChecked: epfchk,
                                              focusNode: _getFocusNode('epf'),
                                              onChanged: (val) {
                                                setState(() {
                                                  epfchk = val!;
                                                  isEpfChecked = val;
                                                  epfController.text = val
                                                      ? monthData['epf'] ?? '0'
                                                      : '0';
                                                  monthData['epfchk'] =
                                                      val ? '1' : '0';
                                                  if (!val) {
                                                    manualOverrides
                                                        .remove('epf');
                                                    dirtyManualFields
                                                        .remove('epf');
                                                  }
                                                });
                                              },
                                              onFieldChanged: (val) =>
                                                  _onAutoCalculatedFieldChanged(
                                                      'epf', val),
                                            ),
                                          ),
                                          _FormFieldSpec(
                                            fieldKey: 'esi',
                                            controller: esiController,
                                            widget: _buildCheckboxInputField(
                                              key: const ValueKey('field_esi'),
                                              label: "ESI",
                                              controller: esiController,
                                              icon: Icons
                                                  .medical_information_rounded,
                                              isChecked: esichk,
                                              focusNode: _getFocusNode('esi'),
                                              onChanged: (val) {
                                                setState(() {
                                                  esichk = val!;
                                                  isEsiChecked = val;
                                                  esiController.text = val
                                                      ? monthData['esi'] ?? '0'
                                                      : '0';
                                                  monthData['esichk'] =
                                                      val ? '1' : '0';
                                                  if (!val) {
                                                    manualOverrides
                                                        .remove('esi');
                                                    dirtyManualFields
                                                        .remove('esi');
                                                  }
                                                });
                                              },
                                              onFieldChanged: (val) =>
                                                  _onAutoCalculatedFieldChanged(
                                                      'esi', val),
                                            ),
                                          ),
                                        ];

                                        return _buildAnimatedSection(
                                          4,
                                          _buildSectionCard(
                                            "Details of Deduction",
                                            Icons.money_off_rounded,
                                            deductionSpecs
                                                .map((spec) => spec.widget)
                                                .toList(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    _buildAnimatedSection(
                                      5,
                                      _buildSectionCard(
                                        "Final Calculation",
                                        Icons.calculate_rounded,
                                        [
                                          AnimatedInputField(
                                            label: "TOTAL DEDUCTIONS",
                                            controller: totaldedController,
                                            icon: Icons
                                                .remove_circle_outline_rounded,
                                            keyboardType: TextInputType.number,
                                            readOnly: true,
                                          ),
                                          AnimatedInputField(
                                            label: "NET SALARY",
                                            controller: netsalaryController,
                                            icon: Icons
                                                .account_balance_wallet_rounded,
                                            keyboardType: TextInputType.number,
                                            readOnly: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _entranceController,
                          curve: const Interval(0.5, 1.0,
                              curve: Curves.easeOutCubic),
                        )),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: const Border(
                                top: BorderSide(
                                    color: Color(0xFFE2E8F0), width: 1.5)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 16,
                                offset: const Offset(0, -8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 24),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1200),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _AnimatedActionButton(
                                      label: "CALCULATE",
                                      icon: Icons.calculate_rounded,
                                      gradientColors: const [
                                        Color(0xFF8B5CF6),
                                        Color(0xFF6D28D9)
                                      ],
                                      onPressed: _handleCalculate,
                                    ),
                                    const SizedBox(width: 16),
                                    _AnimatedActionButton(
                                      label: "SAVE",
                                      icon: Icons.save_rounded,
                                      gradientColors: const [
                                        Color(0xFF3B82F6),
                                        Color(0xFF1D4ED8)
                                      ],
                                      onPressed: _saveData,
                                    ),
                                    const SizedBox(width: 16),
                                    _AnimatedActionButton(
                                      label: "SAVE ALL",
                                      icon: Icons.save_as_rounded,
                                      gradientColors: const [
                                        Color(0xFF10B981),
                                        Color(0xFF047857)
                                      ],
                                      onPressed: _saveAll,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Future<void> _handleCalculate() async {
    if (isBpChanged) {
      const bpDependents = {'npa', 'da', 'hra', 'nps', 'esi', 'epf'};
      manualOverrides.removeAll(bpDependents);
      dirtyManualFields.removeAll(bpDependents);
      isBpChanged = false;
    }

    if (isTaChanged) {
      const taDependents = {'daonta', 'esi', 'epf'};
      manualOverrides.removeAll(taDependents);
      dirtyManualFields.removeAll(taDependents);
      isTaChanged = false;
    }

    // Only check fields that the user actually modified manually in this session
    // and that are not yet confirmed in manualOverrides.
    List<String> unconfirmedManualFields = dirtyManualFields
        .where((field) => !manualOverrides.contains(field))
        .toList();

    if (unconfirmedManualFields.isNotEmpty) {
      if (!mounted) return;
      List<String> modifiedLabels = unconfirmedManualFields
          .map((f) => _autoCalculatedFieldLabels[f] ?? f.toUpperCase())
          .toList();

      bool? confirmOverride = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Confirm Manual Override"),
          content: Text(
            "You have manually modified auto-calculated field(s):\n"
            "${modifiedLabels.join(', ')}\n\n"
            "Do you want to override the calculated data with manually entered values?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Use Auto Values"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text("Override"),
            ),
          ],
        ),
      );

      if (confirmOverride == null) {
        return; // User cancelled
      } else if (confirmOverride == true) {
        setState(() {
          manualOverrides.addAll(unconfirmedManualFields);
          dirtyManualFields.removeAll(unconfirmedManualFields);
        });
      } else {
        setState(() {
          manualOverrides.removeAll(unconfirmedManualFields);
          dirtyManualFields.removeAll(unconfirmedManualFields);
        });
      }
    }

    await _calculateData(widget.shortMonth);
  }

  Future<Map<String, dynamic>> _calculateData(String month,
      {int? customBp,
      bool isIncrement = false,
      Set<String>? overridesToUse}) async {
    Set<String> activeOverrides = overridesToUse ?? manualOverrides;

    try {
      DatabaseReference percentageRef =
          _dbRef.child(sharedData.userPlace).child('percentage');
      DatabaseEvent event = await percentageRef.once();
      DataSnapshot snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        Map<Object?, Object?> rawData = snapshot.value as Map<Object?, Object?>;
        Map<dynamic, dynamic> pData = {};
        rawData.forEach((key, value) {
          pData[key] = value;
        });

        if (mounted) {
          setState(() {
            percentageData = pData;
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Failed to load percentage data from database.')),
          );
        }
        return {};
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error fetching percentage data: $e')));
      }
      return {};
    }

    try {
      int dap = 0, hrap = 0, tap = 0, npap = 0;
      int bpVal = customBp ?? (int.tryParse(bpController.text) ?? 0);
      int npaVal = int.tryParse(npaController.text) ?? 0;
      if (isIncrement) {
        double incrementAmount = bpVal * 0.03;
        incrementAmount = ((incrementAmount + 50) ~/ 100) * 100;
        bpVal = bpVal + incrementAmount.toInt();
        if (bpVal > 218200) {
          bpVal = 218200;
        }
      }
      if (month == widget.shortMonth) {
        bpController.text = bpVal.toString();
      }
      monthData['bp'] = bpVal.toString();

      if (activeOverrides.contains('npa')) {
        npaVal =
            int.tryParse(monthData['npa']?.toString() ?? npaController.text) ??
                0;
        monthData['npa'] = npaVal.toString();
        if (month == widget.shortMonth) {
          npaController.text = npaVal.toString();
        }
      } else {
        if (npachk) {
          npap =
              int.tryParse(percentageData['${month}n']?.toString() ?? '0') ?? 0;
          npaVal = (bpVal * (npap / 100)).round();
          if (npaVal + bpVal > 237500) {
            npaVal = npaVal - (bpVal + npaVal - 237500);
          }
          monthData['npa'] = npaVal.toString();
          if (month == widget.shortMonth) {
            npaController.text = npaVal.toString();
          }
        } else {
          monthData['npa'] = '0';
          npaVal = 0;
          if (month == widget.shortMonth) {
            npaController.text = '0';
          }
        }
      }

      if (activeOverrides.contains('da')) {
        int daVal =
            int.tryParse(monthData['da']?.toString() ?? daController.text) ?? 0;
        monthData['da'] = daVal.toString();
        if (month == widget.shortMonth) {
          daController.text = daVal.toString();
        }
      } else {
        if (dachk) {
          dap =
              int.tryParse(percentageData['${month}d']?.toString() ?? '0') ?? 0;
          int daVal = ((bpVal + npaVal) * (dap / 100)).round();
          monthData['da'] = daVal.toString();
          if (month == widget.shortMonth) {
            daController.text = daVal.toString();
          }
        } else {
          monthData['da'] = '0';
          if (month == widget.shortMonth) {
            daController.text = '0';
          }
        }
      }

      if (activeOverrides.contains('hra')) {
        int hraVal =
            int.tryParse(monthData['hra']?.toString() ?? hraController.text) ??
                0;
        monthData['hra'] = hraVal.toString();
        if (month == widget.shortMonth) {
          hraController.text = hraVal.toString();
        }
      } else {
        if (hrachk) {
          hrap =
              int.tryParse(percentageData['${month}h']?.toString() ?? '0') ?? 0;
          int hraVal = (bpVal * (hrap / 100)).round();
          monthData['hra'] = hraVal.toString();
          if (month == widget.shortMonth) {
            hraController.text = hraVal.toString();
          }
        } else {
          monthData['hra'] = '0';
          if (month == widget.shortMonth) {
            hraController.text = '0';
          }
        }
      }

      if (activeOverrides.contains('daonta')) {
        int daontaVal = int.tryParse(
                monthData['daonta']?.toString() ?? daontaController.text) ??
            0;
        monthData['daonta'] = daontaVal.toString();
        if (month == widget.shortMonth) {
          daontaController.text = daontaVal.toString();
        }
      } else {
        if (tachk) {
          tap =
              int.tryParse(percentageData['${month}d']?.toString() ?? '0') ?? 0;
          int taVal = int.tryParse(monthData['ta']?.toString() ??
                  (taController.text.isNotEmpty ? taController.text : '0')) ??
              0;
          int daontaVal = (taVal * (tap / 100)).round();
          monthData['daonta'] = daontaVal.toString();
          if (month == widget.shortMonth) {
            daontaController.text = daontaVal.toString();
          }
        } else {
          monthData['daonta'] = '0';
          if (month == widget.shortMonth) {
            daontaController.text = '0';
          }
        }
      }

      final Map<String, TextEditingController> allowanceControllers = {
        'bp': bpController,
        'da': daController,
        'hra': hraController,
        'npa': npaController,
        'splpay': splpayController,
        'conv': convController,
        'pg': pgController,
        'annual': annualController,
        'uniform': uniformController,
        'nursing': nursingController,
        'ta': taController,
        'daonta': daontaController,
        'medical': medicalController,
        'dirt': dirtController,
        'washing': washingController,
        'tb': tbController,
        'night': nightController,
        'drive': driveController,
        'cycle': cycleController,
        'pca': pcaController,
        'ot': otController,
        'daext1': daext1Controller,
        'daext2': daext2Controller,
        'daext3': daext3Controller,
        'daext4': daext4Controller,
      };

      allowanceControllers.forEach((key, controller) {
        if (!monthData.containsKey(key) || monthData[key] == null) {
          monthData[key] = controller.text.isNotEmpty ? controller.text : '0';
        }
      });

      // Gross Salary: Automatically calculated from all allowance components in monthData
      double grossTotal = 0;
      for (final key in allowanceControllers.keys) {
        double val = double.tryParse(monthData[key]?.toString() ?? '0') ?? 0;
        grossTotal += val;
      }
      int grossVal = grossTotal.round();
      monthData['gross'] = grossVal.toString();
      if (month == widget.shortMonth) {
        grossController.text = grossVal.toString();
      }

      if (npschk && gpfchk) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text("Error"),
              content: const Text("Both NPS and GPF cannot coexist"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK"),
                ),
              ],
            ),
          );
        }
        return {};
      }

      if (activeOverrides.contains('nps')) {
        int npsVal =
            int.tryParse(monthData['nps']?.toString() ?? npsController.text) ??
                0;
        monthData['nps'] = npsVal.toString();
        if (month == widget.shortMonth) {
          npsController.text = npsVal.toString();
        }
      } else if (npschk && !gpfchk) {
        double npsTotal =
            (double.tryParse(monthData['bp']?.toString() ?? '0') ?? 0) +
                (double.tryParse(monthData['npa']?.toString() ?? '0') ?? 0) +
                (double.tryParse(monthData['da']?.toString() ?? '0') ?? 0);
        int npsVal = (npsTotal * 0.10).round();
        monthData['nps'] = npsVal.toString();
        if (month == widget.shortMonth) {
          npsController.text = npsVal.toString();
        }
      } else {
        monthData['nps'] = '0';
        if (month == widget.shortMonth) {
          npsController.text = '0';
        }
      }

      monthData['epf'] = monthData['esi'] = '0';

      if (activeOverrides.contains('esi')) {
        int esiVal = int.tryParse(esiController.text.isNotEmpty
                ? esiController.text
                : (monthData['esi']?.toString() ?? '0')) ??
            0;
        monthData['esi'] = esiVal.toString();
        if (month == widget.shortMonth) {
          esiController.text = esiVal.toString();
        }
      } else if (esichk) {
        if (grossVal <= 21000) {
          int esiVal = (grossVal * 0.0075).ceil();
          monthData['esi'] = esiVal.toString();
          if (month == widget.shortMonth) {
            esiController.text = esiVal.toString();
          }
        } else {
          monthData['esi'] = '0';
          if (month == widget.shortMonth) {
            esiController.text = '0';
          }
        }
      } else {
        monthData['esi'] = '0';
        if (month == widget.shortMonth) {
          esiController.text = '0';
        }
      }
      if (activeOverrides.contains('epf')) {
        int epfVal = int.tryParse(epfController.text.isNotEmpty
                ? epfController.text
                : (monthData['epf']?.toString() ?? '0')) ??
            0;
        monthData['epf'] = epfVal.toString();
        if (month == widget.shortMonth) {
          epfController.text = epfVal.toString();
        }
      } else if (epfchk) {
        final ceiling = getEpfWageCeiling(month, sharedData.ccurrentYear);
        final maxEpf = getMaxEpfContribution(month, sharedData.ccurrentYear);
        int epfVal = (grossVal >= ceiling) ? maxEpf : (grossVal * 0.12).round();
        monthData['epf'] = epfVal.toString();
        if (month == widget.shortMonth) {
          epfController.text = epfVal.toString();
        }
      } else {
        monthData['epf'] = '0';
        if (month == widget.shortMonth) {
          epfController.text = '0';
        }
      }

      final Map<String, TextEditingController> dedControllers = {
        'incometax': incometaxController,
        'gis': gisController,
        'gpf': gpfController,
        'nps': npsController,
        'epf': epfController,
        'esi': esiController,
        'slf': slfController,
        'society': societyController,
        'recovery': recoveryController,
        'wf': wfController,
        'med': medController,
        'water': waterController,
        'other': otherController,
        'ddext1': ddext1Controller,
        'ddext2': ddext2Controller,
        'ddext3': ddext3Controller,
        'ddext4': ddext4Controller,
      };

      dedControllers.forEach((key, controller) {
        if (!monthData.containsKey(key) || monthData[key] == null) {
          monthData[key] = controller.text.isNotEmpty ? controller.text : '0';
        }
      });

      if (month == 'feb' || isRetirementMonthForMonth(month)) {
        monthData['incometax'] = '0';
        if (month == widget.shortMonth) incometaxController.text = '0';
      }

      // Total Deductions: Automatically calculated as sum of all 17 deduction components
      double dedTotal = 0;
      for (final key in dedControllers.keys) {
        double val = double.tryParse(monthData[key]?.toString() ?? '0') ?? 0;
        dedTotal += val;
      }
      int totalDedVal = dedTotal.round();
      monthData['totalded'] = totalDedVal.toString();
      if (month == widget.shortMonth) {
        totaldedController.text = totalDedVal.toString();
      }

      // Net Salary: Automatically calculated as Gross Salary - Total Deductions
      int netVal = grossVal - totalDedVal;
      monthData['netsalary'] = netVal.toString();
      if (month == widget.shortMonth) {
        netsalaryController.text = netVal.toString();
      }

      if (activeOverrides.isNotEmpty) {
        monthData['manual_overrides'] = activeOverrides.join(',');
      } else {
        monthData.remove('manual_overrides');
      }

      monthData['othercustom'] =
          otherCustomEntries.map((e) => e.toMap()).toList();
      monthData['daextcustom'] =
          daextCustomEntries.map((e) => e.toMap()).toList();

      return Map<String, dynamic>.from(monthData);
    } catch (error) {
      final String message = "Error: $error";
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return {};
    }
  }

  Future<void> _saveData() async {
    if (checkYearFrozenAndShowDialog(context)) return;

    final calculatedData = await _calculateData(widget.shortMonth);
    if (calculatedData.isEmpty) {
      return;
    }

    try {
      DatabaseReference userMonthDataRef =
          _dbRef.child(sharedData.userPlace).child('monthdata');

      DatabaseReference currentMonthNodeRef =
          userMonthDataRef.child(widget.shortMonth).child(widget.biometricId);
      await currentMonthNodeRef.update(calculatedData);

      await fetchIncrement();

      bool needsJulyIncrement =
          widget.shortMonth == 'jun' && mIncrement == 'JULY';
      bool needsJanuaryIncrement =
          widget.shortMonth == 'dec' && mIncrement == 'JANUARY';

      if (needsJulyIncrement || needsJanuaryIncrement) {
        String nextIncrementMonth = needsJulyIncrement ? 'jul' : 'jan';
        int baseBp = int.tryParse(calculatedData['bp']?.toString() ?? '0') ??
            (int.tryParse(bpController.text) ?? 0);
        final incrementedData = await _calculateData(
          nextIncrementMonth,
          customBp: baseBp,
          isIncrement: true,
          overridesToUse: {},
        );
        if (incrementedData.isNotEmpty) {
          DatabaseReference nextMonthNodeRef = userMonthDataRef
              .child(nextIncrementMonth)
              .child(widget.biometricId);
          await nextMonthNodeRef.update(incrementedData);
        }
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Success"),
            content: const Text("Data Saved Successfully"),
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
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Error"),
            content: Text("Failed to save data:\n$e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _saveAll() async {
    if (checkYearFrozenAndShowDialog(context)) return;

    final List<String> months = [
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sept',
      'oct',
      'nov',
      'dec',
      'jan',
      'feb'
    ];
    final int targetIndex = months.indexOf(widget.shortMonth);

    if (targetIndex == -1) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Error"),
            content: Text("Invalid month selected: ${widget.shortMonth}"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
      return;
    }

    bool dialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: const Padding(
            padding: EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text("Saving...",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );

    List<String> updatedmonths = [];
    bool isSuccess = false;
    String saveError = '';

    try {
      DatabaseReference monthRef =
          _dbRef.child(sharedData.userPlace).child('monthdata');

      await fetchIncrement();
      await fetchRetierment();

      DateTime? retirementDate;
      List<String> years = sharedData.ccurrentYear.split("-");
      int startYear = int.tryParse(years[0]) ?? DateTime.now().year;

      if (dRetierment.trim().isNotEmpty) {
        retirementDate = parseDateDDMMYYYY(dRetierment);
      }

      int currentBp = int.tryParse(bpController.text) ?? 0;

      for (int i = targetIndex; i < months.length; i++) {
        final currentMonth = months[i];
        final currentMonthDate = getMonthDate(currentMonth, startYear);

        bool shouldClear = retirementDate != null &&
            currentMonthDate.isAfter(
              DateTime(retirementDate.year, retirementDate.month, 1),
            );

        if (shouldClear) {
          monthData.updateAll((key, value) {
            if (key == 'biometricid' || key == 'name' || key == 'designation') {
              return value;
            }
            return "0";
          });
          await monthRef
              .child(currentMonth)
              .child(widget.biometricId)
              .update(monthData);
        } else {
          updatedmonths.add(currentMonth);

          bool isIncrementMonth =
              (currentMonth == 'jul' && mIncrement == 'JULY') ||
                  (currentMonth == 'jan' && mIncrement == 'JANUARY');

          if (isIncrementMonth) {
            int prevBp = currentBp;
            double incrementAmount = prevBp * 0.03;
            int incAmountInt = ((incrementAmount + 50) ~/ 100) * 100;
            currentBp = prevBp + incAmountInt;
            if (currentBp > 218200) currentBp = 218200;
          } else if (i > targetIndex) {
            // Carry forward currentBp from previous month
          } else {
            currentBp = int.tryParse(bpController.text) ?? currentBp;
          }

          final monthDataForCurrent = await _calculateData(
            currentMonth,
            customBp: currentBp,
            overridesToUse:
                currentMonth == widget.shortMonth ? manualOverrides : {},
          );

          if (monthDataForCurrent.isEmpty) {
            throw Exception(
                "Calculation or validation failed for ${currentMonth.toUpperCase()}.");
          }

          if (currentMonth == 'feb') {
            monthDataForCurrent['incometax'] = '0';
          }
          await monthRef
              .child(currentMonth)
              .child(widget.biometricId)
              .update(monthDataForCurrent);
        }
      }

      isSuccess = true;
    } catch (e) {
      isSuccess = false;
      saveError = e.toString();
    } finally {
      if (dialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogOpen = false;
      }

      if (mounted) {
        if (isSuccess) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text("Success"),
              content: Text(
                "Data Saved Successfully for months:\n${updatedmonths.map((m) => m.toUpperCase()).join(', ')}",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK"),
                ),
              ],
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text("Error"),
              content: Text("Failed to save data:\n$saveError"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK"),
                ),
              ],
            ),
          );
        }
      }
    }
  }

  DateTime getMonthDate(String shortMonth, int fyStartYear) {
    const monthMap = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sept': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };

    final m = monthMap[shortMonth]!;
    final year = (m == 1 || m == 2) ? fyStartYear + 1 : fyStartYear;
    return DateTime(year, m, 1);
  }

  bool isRetirementMonthForMonth(String shortMonth) {
    if (dRetierment.trim().isEmpty) return false;
    final retirementDate = parseDateDDMMYYYY(dRetierment);
    if (retirementDate == null) return false;

    final years = sharedData.ccurrentYear.split("-");
    final startYear = int.tryParse(years[0]) ?? DateTime.now().year;
    final monthDate = getMonthDate(shortMonth, startYear);

    return retirementDate.year == monthDate.year &&
        retirementDate.month == monthDate.month;
  }

  bool get isRetirementMonth => isRetirementMonthForMonth(widget.shortMonth);
}

class AnimatedInputField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final bool readOnly;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  const AnimatedInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
    this.readOnly = false,
    this.enabled = true,
    this.onChanged,
    this.focusNode,
    this.onTap,
    this.suffixIcon,
  });

  @override
  State<AnimatedInputField> createState() => _AnimatedInputFieldState();
}

class _AnimatedInputFieldState extends State<AnimatedInputField> {
  bool _isHovered = false;
  FocusNode? _effectiveFocusNode;
  bool _createdOwnFocusNode = false;

  @override
  void initState() {
    super.initState();
    _setupFocusNode();
  }

  @override
  void didUpdateWidget(AnimatedInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _removeFocusListener();
      _setupFocusNode();
    }
  }

  void _setupFocusNode() {
    if (widget.focusNode != null) {
      _effectiveFocusNode = widget.focusNode;
      _createdOwnFocusNode = false;
    } else {
      _effectiveFocusNode = FocusNode();
      _createdOwnFocusNode = true;
    }
    _effectiveFocusNode?.addListener(_onFocusChange);
  }

  void _removeFocusListener() {
    _effectiveFocusNode?.removeListener(_onFocusChange);
    if (_createdOwnFocusNode) {
      _effectiveFocusNode?.dispose();
    }
  }

  @override
  void dispose() {
    _removeFocusListener();
    super.dispose();
  }

  void _onFocusChange() {
    if (_effectiveFocusNode == null) return;
    bool isEffectivelyReadOnly = widget.readOnly || !widget.enabled;
    final isNumberField = widget.keyboardType == TextInputType.number ||
        widget.keyboardType ==
            const TextInputType.numberWithOptions(
                signed: true, decimal: true) ||
        widget.keyboardType ==
            const TextInputType.numberWithOptions(decimal: true);

    if (_effectiveFocusNode!.hasFocus) {
      if (!isEffectivelyReadOnly &&
          isNumberField &&
          widget.controller.text == '0') {
        widget.controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.controller.text.length,
        );
      }
    } else {
      if (!isEffectivelyReadOnly &&
          isNumberField &&
          widget.controller.text.trim().isEmpty) {
        widget.controller.text = '0';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEffectivelyReadOnly = widget.readOnly || !widget.enabled;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(
            0.0, _isHovered && !isEffectivelyReadOnly ? -2.0 : 0.0, 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: isMobile ? 3 : 8),
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 13,
                  fontWeight: FontWeight.w800,
                  color: isEffectivelyReadOnly
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF475569),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                boxShadow: [
                  if (_isHovered && !isEffectivelyReadOnly)
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                      blurRadius: isMobile ? 8 : 12,
                      offset: Offset(0, isMobile ? 2 : 4),
                    ),
                ],
              ),
              child: TextField(
                focusNode: _effectiveFocusNode,
                readOnly: isEffectivelyReadOnly,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                controller: widget.controller,
                onTap: () {
                  if (widget.onTap != null) {
                    widget.onTap!();
                  } else if (!isEffectivelyReadOnly &&
                      widget.keyboardType == TextInputType.number &&
                      widget.controller.text == '0') {
                    widget.controller.selection = TextSelection(
                      baseOffset: 0,
                      extentOffset: widget.controller.text.length,
                    );
                  }
                },
                style: TextStyle(
                  color: isEffectivelyReadOnly
                      ? const Color(0xFF64748B)
                      : const Color(0xFF0F172A),
                  fontSize: isMobile ? 13 : 15,
                  fontWeight:
                      isEffectivelyReadOnly ? FontWeight.w700 : FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isEffectivelyReadOnly
                      ? const Color(0xFFF1F5F9)
                      : (_isHovered ? Colors.white : const Color(0xFFF8FAFC)),
                  prefixIcon: Icon(
                    widget.icon,
                    color: isEffectivelyReadOnly
                        ? const Color(0xFF94A3B8)
                        : (_isHovered
                            ? const Color(0xFF2563EB)
                            : const Color(0xFF94A3B8)),
                    size: isMobile ? 16 : 20,
                  ),
                  suffixIcon: widget.suffixIcon ??
                      (isEffectivelyReadOnly
                          ? Icon(Icons.lock_outline_rounded,
                              color: const Color(0xFFCBD5E1),
                              size: isMobile ? 14 : 18)
                          : null),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 10 : 18,
                    horizontal: isMobile ? 10 : 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide:
                        const BorderSide(color: Color(0xFF94A3B8), width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: BorderSide(
                      color: _isHovered && !isEffectivelyReadOnly
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF94A3B8),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide:
                        const BorderSide(color: Color(0xFF2563EB), width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide:
                        const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide:
                        const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                  ),
                ),
                onChanged: (value) {
                  String newValue = value;
                  if (!isEffectivelyReadOnly &&
                      widget.keyboardType == TextInputType.number &&
                      newValue.length > 1 &&
                      newValue.startsWith('0')) {
                    newValue = newValue.replaceFirst(RegExp(r'^0+'), '');
                    if (newValue.isEmpty) newValue = '0';
                  }
                  if (widget.controller.text != newValue) {
                    final currentSelection = widget.controller.selection;
                    widget.controller.value = TextEditingValue(
                      text: newValue,
                      selection: currentSelection,
                    );
                  }
                  if (widget.onChanged != null) {
                    widget.onChanged!(newValue);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onPressed;

  const _AnimatedActionButton({
    required this.label,
    required this.icon,
    required this.gradientColors,
    required this.onPressed,
  });

  @override
  State<_AnimatedActionButton> createState() => _AnimatedActionButtonState();
}

class _AnimatedActionButtonState extends State<_AnimatedActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onPressed();
        },
        onTapCancel: () => _controller.reverse(),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: isMobile ? 44 : 60,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                  boxShadow: [
                    BoxShadow(
                      color: widget.gradientColors.first
                          .withValues(alpha: _isHovered ? 0.4 : 0.2),
                      blurRadius: _isHovered
                          ? (isMobile ? 12 : 20)
                          : (isMobile ? 6 : 10),
                      offset: Offset(0, isMobile ? 4 : 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon,
                        color: Colors.white, size: isMobile ? 18 : 24),
                    SizedBox(width: isMobile ? 6 : 12),
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 13 : 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
