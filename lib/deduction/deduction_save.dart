import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:incometax/shared.dart';

class CustomOtherEntry {
  String id;
  TextEditingController nameController;
  TextEditingController amountController;

  CustomOtherEntry({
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

class DeductionUpdatePage extends StatefulWidget {
  final String biometricId;
  final String name;
  final String hrr;
  final String oname;
  final String opan;
  final String po;
  final String ppf;
  final String lic;
  final String hlp;
  final String hli;
  final String atg;
  final String tution;
  final String cea;
  final String fd;
  final String nsc;
  final String atc;
  final String ulip;
  final String atccd1;
  final String gpf;
  final String gis;
  final String elss;
  final String ssy;
  final String atccdnps;
  final String atd;
  final String atdp;
  final String atdps;
  final String atu;
  final String ate;
  final String relief;
  final String atee;
  final String rpaid;
  final String convcontuniform;
  final String ma;
  final String other;
  final String atccd2;
  final String totalsav;
  final String maxsav;
  final String htype;
  final String rent;
  final String ext3;
  final String ext4;
  final String ext5;

  const DeductionUpdatePage({
    super.key,
    required this.biometricId,
    required this.name,
    required this.hrr,
    required this.oname,
    required this.opan,
    required this.po,
    required this.ppf,
    required this.lic,
    required this.hlp,
    required this.hli,
    required this.atg,
    required this.tution,
    required this.cea,
    required this.fd,
    required this.nsc,
    required this.atc,
    required this.ulip,
    required this.atccd1,
    required this.gpf,
    required this.gis,
    required this.elss,
    required this.ssy,
    required this.atccdnps,
    required this.atd,
    required this.atdp,
    required this.atdps,
    required this.atu,
    required this.ate,
    required this.relief,
    required this.atee,
    required this.rpaid,
    required this.convcontuniform,
    required this.ma,
    required this.other,
    required this.atccd2,
    required this.totalsav,
    required this.maxsav,
    required this.htype,
    required this.rent,
    required this.ext3,
    required this.ext4,
    required this.ext5,
  });

  @override
  State<DeductionUpdatePage> createState() => DeductionUpdatePageState();
}

class DeductionUpdatePageState extends State<DeductionUpdatePage> with SingleTickerProviderStateMixin {
  final biometricIdController = TextEditingController();
  final nameController = TextEditingController();
  final hrrController = TextEditingController();
  final onameController = TextEditingController();
  final opanController = TextEditingController();
  final poController = TextEditingController();
  final ppfController = TextEditingController();
  final licController = TextEditingController();
  final hlpController = TextEditingController();
  final hliController = TextEditingController();
  final atgController = TextEditingController();
  final tutionController = TextEditingController();
  final ceaController = TextEditingController();
  final fdController = TextEditingController();
  final nscController = TextEditingController();
  final atcController = TextEditingController();
  final ulipController = TextEditingController();
  final atccd1Controller = TextEditingController();
  final gpfController = TextEditingController();
  final gisController = TextEditingController();
  final elssController = TextEditingController();
  final ssyController = TextEditingController();
  final atccdnpsController = TextEditingController();
  final atdController = TextEditingController();
  final atdpController = TextEditingController();
  final atdpsController = TextEditingController();
  final atuController = TextEditingController();
  final ateController = TextEditingController();
  final reliefController = TextEditingController();
  final ateeController = TextEditingController();
  final rpaidController = TextEditingController();
  final convcontuniformController = TextEditingController();
  final maController = TextEditingController();
  final otherController = TextEditingController();
  final atccd2Controller = TextEditingController();
  final totalsavController = TextEditingController();
  final maxsavController = TextEditingController();
  late String htypeController = 'SELF';
  final rentController = TextEditingController();
  final ext3Controller = TextEditingController();
  final ext4Controller = TextEditingController();
  final ext5Controller = TextEditingController();

  List<CustomOtherEntry> otherCustomEntries = [];

  int gis = 0, gpf = 0, atccd1 = 0, atccd2 = 0, taxexem = 0;
  bool isCea = false;
  bool isLoading = true;
  bool shouldRefetch = true;
  bool isEnabled = true;
  String errorMessage = '';

  late AnimationController _entranceController;
  final DatabaseReference database = FirebaseDatabase.instance.ref();
  late DatabaseReference bioRef = database.child(sharedData.userPlace);
  final List<String> months = ['mar','apr','may','jun','jul','aug','sept','oct','nov','dec','jan','feb'];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _initializeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    htypeController = widget.htype;
  }

  Future<void> _initializeData() async {
    gis = 0;
    gpf = 0;
    atccd1 = 0;
    atccd2 = 0;
    taxexem = 0;

    await Future.wait(months.map((month) => fetchMonthData(month)));
    await fetchArrData();

    setState(() {
      convcontuniformController.text = taxexem.toString();
      atccd1Controller.text = atccd1.toString();
      gpfController.text = gpf.toString();
      gisController.text = gis.toString();
      atccd2Controller.text = atccd2.toString();
    });

    biometricIdController.text = widget.biometricId;
    nameController.text = widget.name;
    hrrController.text = widget.hrr;
    onameController.text = widget.oname;
    opanController.text = widget.opan;
    poController.text = widget.po;
    ppfController.text = widget.ppf;
    licController.text = widget.lic;
    hlpController.text = widget.hlp;
    hliController.text = widget.hli;
    atgController.text = widget.atg;
    tutionController.text = widget.tution;
    ceaController.text = widget.cea;
    fdController.text = widget.fd;
    nscController.text = widget.nsc;
    atcController.text = widget.atc;
    ulipController.text = widget.ulip;
    elssController.text = widget.elss;
    ssyController.text = widget.ssy;
    atccdnpsController.text = widget.atccdnps;
    atdController.text = widget.atd;
    atdpController.text = widget.atdp;
    atdpsController.text = widget.atdps;
    atuController.text = widget.atu;
    ateController.text = widget.ate;
    reliefController.text = widget.relief;
    ateeController.text = widget.atee;
    rpaidController.text = widget.rpaid;
    convcontuniformController.text = taxexem.toString();
    maController.text = widget.ma;
    htypeController = widget.htype;
    rentController.text = widget.rent;
    ext3Controller.text = widget.ext3;
    ext4Controller.text = widget.ext4;
    ext5Controller.text = widget.ext5;

    try {
      DatabaseEvent dedEvent = await bioRef.child('deddata').child(widget.biometricId).once();
      if (dedEvent.snapshot.exists && dedEvent.snapshot.value is Map) {
        Map<dynamic, dynamic> dedData = dedEvent.snapshot.value as Map<dynamic, dynamic>;
        _parseCustomEntriesFromData(dedData);
      }
    } catch (_) {}

    if (otherCustomEntries.isNotEmpty) {
      _recalculateOtherTotal();
    } else {
      otherController.text = widget.other;
    }

    totalsavController.text = widget.totalsav;
    maxsavController.text = widget.maxsav;

    if (mounted) {
      setState(() {
        isLoading = false;
      });
      _entranceController.forward();
    }
  }

  @override
  void dispose() {
    for (var e in otherCustomEntries) {
      e.dispose();
    }
    _entranceController.dispose();
    biometricIdController.dispose();
    nameController.dispose();
    hrrController.dispose();
    onameController.dispose();
    opanController.dispose();
    poController.dispose();
    ppfController.dispose();
    licController.dispose();
    hlpController.dispose();
    hliController.dispose();
    atgController.dispose();
    tutionController.dispose();
    ceaController.dispose();
    fdController.dispose();
    nscController.dispose();
    atcController.dispose();
    ulipController.dispose();
    atccd1Controller.dispose();
    gpfController.dispose();
    gisController.dispose();
    elssController.dispose();
    ssyController.dispose();
    atccdnpsController.dispose();
    atdController.dispose();
    atdpController.dispose();
    atdpsController.dispose();
    atuController.dispose();
    ateController.dispose();
    reliefController.dispose();
    ateeController.dispose();
    rpaidController.dispose();
    convcontuniformController.dispose();
    maController.dispose();
    otherController.dispose();
    atccd2Controller.dispose();
    totalsavController.dispose();
    maxsavController.dispose();
    rentController.dispose();
    ext3Controller.dispose();
    ext4Controller.dispose();
    ext5Controller.dispose();
    super.dispose();
  }

  Future<void> fetchMonthData(var month) async {
    try {
      DatabaseEvent event = await database.child(sharedData.userPlace).child('monthdata').child(month).child(widget.biometricId).once();
      DataSnapshot snapshot = event.snapshot;

      if (snapshot.exists) {
        Map<dynamic, dynamic> monthData = snapshot.value as Map<dynamic, dynamic>;

        final nps = int.tryParse(monthData['nps'] ?? '0') ?? 0;
        final bp = int.tryParse(monthData['bp'] ?? '0') ?? 0;
        final da = int.tryParse(monthData['da'] ?? '0') ?? 0;
        final npa = int.tryParse(monthData['npa'] ?? '0') ?? 0;
        final gisValue = int.tryParse(monthData['gis'] ?? '0') ?? 0;
        final gpfValue = int.tryParse(monthData['gpf'] ?? '0') ?? 0;
        final drive = int.tryParse(monthData['drive'] ?? '0') ?? 0;
        final conv = int.tryParse(monthData['conv'] ?? '0') ?? 0;
        final uniform = int.tryParse(monthData['uniform'] ?? '0') ?? 0;

        if (nps > 0) {
          atccd2 += ((bp + da + npa)*0.14).round();
        }

        gis += gisValue;
        gpf += gpfValue;
        atccd1 += nps;
        taxexem += drive + conv + uniform;

      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No Data Found")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch data: $e")),
        );
      }
    }
  }

  Future<void> fetchArrData() async {
    try {
      DatabaseEvent event = await database.child(sharedData.userPlace).child('arrdata').child(widget.biometricId).once();
      DataSnapshot snapshot = event.snapshot;
      if (snapshot.exists) {
        Map<dynamic, dynamic> arrData = snapshot.value as Map<dynamic, dynamic>;
        final mmtution = int.tryParse(arrData['mmtution']?.toString() ?? '0') ?? 0;
        final jatution = int.tryParse(arrData['jatution']?.toString() ?? '0') ?? 0;
        final sntution = int.tryParse(arrData['sntution']?.toString() ?? '0') ?? 0;
        final dftution = int.tryParse(arrData['dftution']?.toString() ?? '0') ?? 0;

        isCea = (mmtution + jatution + sntution + dftution) > 0;

        final mmconv = int.tryParse(arrData['mmconv']?.toString() ?? '0') ?? 0;
        final mmuniform = int.tryParse(arrData['mmuniform']?.toString() ?? '0') ?? 0;
        final mmdrive = int.tryParse(arrData['mmdrive']?.toString() ?? '0') ?? 0;

        final jaconv = int.tryParse(arrData['jaconv']?.toString() ?? '0') ?? 0;
        final jauniform = int.tryParse(arrData['jauniform']?.toString() ?? '0') ?? 0;
        final jadrive = int.tryParse(arrData['jadrive']?.toString() ?? '0') ?? 0;

        final snconv = int.tryParse(arrData['snconv']?.toString() ?? '0') ?? 0;
        final snuniform = int.tryParse(arrData['snuniform']?.toString() ?? '0') ?? 0;
        final sndrive = int.tryParse(arrData['sndrive']?.toString() ?? '0') ?? 0;

        final dfconv = int.tryParse(arrData['dfconv']?.toString() ?? '0') ?? 0;
        final dfuniform = int.tryParse(arrData['dfuniform']?.toString() ?? '0') ?? 0;
        final dfdrive = int.tryParse(arrData['dfdrive']?.toString() ?? '0') ?? 0;

        final arrTaxExem = mmconv + mmuniform + mmdrive +
                           jaconv + jauniform + jadrive +
                           snconv + snuniform + sndrive +
                           dfconv + dfuniform + dfdrive;
        taxexem += arrTaxExem;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch data: $e")),
        );
      }
    }
  }

  void _parseCustomEntriesFromData(Map<dynamic, dynamic> data) {
    for (var e in otherCustomEntries) {
      e.dispose();
    }
    otherCustomEntries.clear();
    if (data['othercustom'] != null && data['othercustom'] is List) {
      for (var item in data['othercustom']) {
        if (item is Map) {
          otherCustomEntries.add(CustomOtherEntry(
            id: DateTime.now().microsecondsSinceEpoch.toString() + UniqueKey().toString(),
            name: item['name']?.toString() ?? '',
            amount: item['amount']?.toString() ?? '0',
          ));
        }
      }
    }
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
      });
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
              currentTotal += double.tryParse(entry.amountController.text.trim()) ?? 0;
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: const [
                  Icon(Icons.playlist_add_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Custom Other Exemptions",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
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
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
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
                                border: Border.all(color: const Color(0xFFE2E8F0)),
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
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                          onChanged: (_) {
                                            setDialogState(() {});
                                            _recalculateOtherTotal();
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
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
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
                                      if (newValue.length > 1 && newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text != newValue) {
                                        final cursorPosition = TextSelection.collapsed(offset: newValue.length);
                                        entry.amountController.value = TextEditingValue(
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
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
                                      if (newValue.length > 1 && newValue.startsWith('0')) {
                                        newValue = newValue.replaceFirst(RegExp(r'^0+'), '');
                                        if (newValue.isEmpty) newValue = '0';
                                      }
                                      if (entry.amountController.text != newValue) {
                                        final cursorPosition = TextSelection.collapsed(offset: newValue.length);
                                        entry.amountController.value = TextEditingValue(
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
                                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          setDialogState(() {
                            otherCustomEntries.add(
                              CustomOtherEntry(
                                id: DateTime.now().microsecondsSinceEpoch.toString() + UniqueKey().toString(),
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
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total Other Amount:", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(
                              "₹ ${currentTotal == currentTotal.roundToDouble() ? currentTotal.round() : currentTotal}",
                              style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB), fontSize: 16),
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
                  child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool _validateValue(TextEditingController controller, String value) {
    final parsedValue = int.tryParse(value);

    if (controller == hliController && parsedValue != null && parsedValue > 200000) {
      controller.text = '200000';
      _showDialog("Excess","Value exceeds 200000");
      return false;
    } else if (controller == atccdnpsController || controller == atdpController || controller == atdpsController) {
      if (parsedValue != null && parsedValue > 50000) {
        controller.text = '50000';
        _showDialog("Excess","Value exceeds 50000");
        return false;
      }
    } else if (controller == atdController && parsedValue != null && parsedValue > 25000) {
      controller.text = '25000';
      _showDialog("Excess","Value exceeds 25000");
      return false;
    }

    return true;
  }

  Future<void> _saveData() async {
    if (checkYearFrozenAndShowDialog(context)) return;
    if (biometricIdController.text.isEmpty) {
      _showDialog("Error", "Biometric ID cannot be blank.");
      return;
    }

    if (ceaController.text == '0' && isCea) {
      _showDialog("Error", "CEA cannot be blank when tuition fees are present.");
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  strokeWidth: 3,
                ),
                SizedBox(width: 24),
                Text("Saving...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
              ],
            ),
          ),
        ),
      ),
    );

    _calculateData();

    try {
      await bioRef.child('deddata').child(biometricIdController.text).update({
        'biometricid': biometricIdController.text,
        'name': nameController.text,
        'hrr': hrrController.text,
        'oname': onameController.text,
        'opan': opanController.text,
        'po': poController.text,
        'ppf': ppfController.text,
        'lic': licController.text,
        'hlp': hlpController.text,
        'hli': hliController.text,
        '80g': atgController.text,
        'tution': tutionController.text,
        'cea': ceaController.text,
        'fd': fdController.text,
        'nsc': nscController.text,
        '80c': atcController.text,
        'ulip': ulipController.text,
        '80ccd1': atccd1Controller.text,
        'gpf': gpfController.text,
        'gis': gisController.text,
        'elss': elssController.text,
        'ssy': ssyController.text,
        '80ccdnps': atccdnpsController.text,
        '80d': atdController.text,
        '80dp': atdpController.text,
        '80dps': atdpsController.text,
        '80u': atuController.text,
        '80e': ateController.text,
        'relief': reliefController.text,
        '80ee': ateeController.text,
        'rpaid': rpaidController.text,
        'taexem': convcontuniformController.text,
        'ma': maController.text,
        'other': otherController.text,
        'othercustom': otherCustomEntries.map((e) => e.toMap()).toList(),
        '80ccd2': atccd2Controller.text,
        'totalsav': totalsavController.text,
        'maxsav': maxsavController.text,
        'htype': htypeController,
        'rent': rentController.text,
        'ext3': ext3Controller.text,
        'ext4': ext4Controller.text,
        'ext5': ext5Controller.text,
      });

      if (mounted) {
        Navigator.pop(context);
        _showDialog("Success", "Employee data has been successfully updated.");
      }
    } catch (error) {
      if (mounted) {
        Navigator.pop(context);
        _showDialog("Error", "Failed to add data: \n$error");
      }
    }
  }

  void _calculateData() {
    final po = int.tryParse(poController.text) ?? 0;
    final ppf = int.tryParse(ppfController.text) ?? 0;
    final lic = int.tryParse(licController.text) ?? 0;
    final hlp = int.tryParse(hlpController.text) ?? 0;
    final tution = int.tryParse(tutionController.text) ?? 0;
    final fd = int.tryParse(fdController.text) ?? 0;
    final nsc = int.tryParse(nscController.text) ?? 0;
    final atc = int.tryParse(atcController.text) ?? 0;
    final ulip = int.tryParse(ulipController.text) ?? 0;
    final atccd1 = int.tryParse(atccd1Controller.text) ?? 0;
    final gpf = int.tryParse(gpfController.text) ?? 0;
    final gis = int.tryParse(gisController.text) ?? 0;
    final elss = int.tryParse(elssController.text) ?? 0;
    final ssy = int.tryParse(ssyController.text) ?? 0;
    final ext3 = int.tryParse(ext3Controller.text) ?? 0;
    final totalsav = po + ppf + lic + hlp + tution + fd + nsc + atc + ulip + atccd1 + gpf + gis + elss + ssy + ext3;
    totalsavController.text = totalsav.toString();
    if (totalsav > 150000){
      maxsavController.text = '150000';
    } else {
      maxsavController.text = totalsavController.text;
    }
  }

  void _showDialog(String title, String content) {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            content: Text(content, style: const TextStyle(fontSize: 15, color: Color(0xFF475569))),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        );
      });
    }
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    final delay = (index * 0.15).clamp(0.0, 1.0);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Stack(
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
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          onPressed: () => Navigator.pop(context, true),
                          tooltip: 'Go Back',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.home_rounded, color: Colors.white),
                          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                          tooltip: 'Home Dashboard',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Update Deductions",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "ID: ${widget.biometricId} - ${widget.name}",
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
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: isLoading
                          ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildAnimatedSection(
                            0,
                            _buildSectionCard(
                              "Employee Information",
                              Icons.badge_rounded,
                              [
                                _AnimatedInputField(label: "BIOMETRIC ID", controller: biometricIdController, icon: Icons.fingerprint_rounded, readOnly: true),
                                _AnimatedInputField(label: "NAME", controller: nameController, icon: Icons.person_outline_rounded, readOnly: true),
                              ],
                              forceCrossAxisCount: 1,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildAnimatedSection(
                            1,
                            _buildSectionCard(
                              "Savings (Section 80C)",
                              Icons.savings_rounded,
                              [
                                _AnimatedInputField(label: "POST OFFICE", controller: poController, icon: Icons.local_post_office_rounded),
                                _AnimatedInputField(label: "PPF", controller: ppfController, icon: Icons.account_balance_rounded),
                                _AnimatedInputField(label: "LIC", controller: licController, icon: Icons.health_and_safety_rounded),
                                _AnimatedInputField(label: "HOUSE LOAN PRINCIPLE", controller: hlpController, icon: Icons.real_estate_agent_rounded),
                                _AnimatedInputField(label: "FD", controller: fdController, icon: Icons.account_balance_wallet_rounded),
                                _AnimatedInputField(label: "NSC", controller: nscController, icon: Icons.receipt_long_rounded),
                                _AnimatedInputField(label: "80C", controller: atcController, icon: Icons.article_rounded),
                                _AnimatedInputField(label: "ULIP", controller: ulipController, icon: Icons.trending_up_rounded),
                                _AnimatedInputField(label: "80CCD(1)NPS", controller: atccd1Controller, icon: Icons.shield_rounded),
                                _AnimatedInputField(label: "GPF", controller: gpfController, icon: Icons.monetization_on_rounded),
                                _AnimatedInputField(label: "GIS", controller: gisController, icon: Icons.security_rounded),
                                _AnimatedInputField(label: "ELSS", controller: elssController, icon: Icons.pie_chart_rounded),
                                _AnimatedInputField(label: "SUKANYA SAMRIDHI YOJNA", controller: ssyController, icon: Icons.girl_rounded),
                                _AnimatedInputField(label: "TUTION FEES RECIEPT", controller: tutionController, icon: Icons.school_rounded),
                                _AnimatedInputField(label: "OTHER", controller: ext3Controller, icon: Icons.more_horiz_rounded),
                                _AnimatedInputField(label: "MAX SAVINGS", controller: maxsavController, icon: Icons.verified_rounded, readOnly: true),
                                _AnimatedInputField(label: "TOTAL SAVINGS", controller: totalsavController, icon: Icons.functions_rounded, readOnly: true),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildAnimatedSection(
                            2,
                            _buildSectionCard(
                              "Exemptions & Allowances",
                              Icons.receipt_long_rounded,
                              [
                                _AnimatedInputField(label: "80CCD(2) NPS EMPLOYER", controller: atccd2Controller, icon: Icons.business_rounded),
                                _AnimatedInputField(label: "HOUSING LOAN INTEREST", controller: hliController, icon: Icons.house_rounded, onChanged: (v) => _validateValue(hliController, v)),
                                _AnimatedInputField(label: "80G", controller: atgController, icon: Icons.volunteer_activism_rounded),
                                _AnimatedInputField(label: "CEA", controller: ceaController, icon: Icons.child_care_rounded),
                                _AnimatedInputField(label: "80CCD(1B)", controller: atccdnpsController, icon: Icons.account_balance_rounded, onChanged: (v) => _validateValue(atccdnpsController, v)),
                                _AnimatedInputField(label: "80D", controller: atdController, icon: Icons.health_and_safety_rounded, onChanged: (v) => _validateValue(atdController, v)),
                                _AnimatedInputField(label: "80DP", controller: atdpController, icon: Icons.medical_services_rounded, onChanged: (v) => _validateValue(atdpController, v)),
                                _AnimatedInputField(label: "80DPS", controller: atdpsController, icon: Icons.local_hospital_rounded, onChanged: (v) => _validateValue(atdpsController, v)),
                                _AnimatedInputField(label: "80U", controller: atuController, icon: Icons.accessible_rounded),
                                _AnimatedInputField(label: "80E", controller: ateController, icon: Icons.school_rounded),
                                _AnimatedInputField(label: "80EE", controller: ateeController, icon: Icons.home_rounded),
                                _AnimatedInputField(label: "UNIFORM, CONVEYANCE & CONTIGENCY", controller: convcontuniformController, icon: Icons.directions_car_rounded, readOnly: true),
                                _AnimatedInputField(label: "MEDICAL ALLOWANCE", controller: maController, icon: Icons.medication_rounded),
                                _AnimatedInputField(
                                  label: "OTHER",
                                  controller: otherController,
                                  icon: Icons.more_horiz_rounded,
                                  onTap: () => _showCustomOtherDialog(context),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.playlist_add_rounded, color: Color(0xFF2563EB)),
                                    tooltip: "Manage Custom Other Entries",
                                    onPressed: () => _showCustomOtherDialog(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildAnimatedSection(
                            3,
                            _buildSectionCard(
                              "HRA Rebate Details",
                              Icons.home_work_rounded,
                              [
                                _AnimatedInputField(label: "HOUSE RENT RECIEPT", controller: hrrController, icon: Icons.receipt_rounded),
                                _AnimatedInputField(label: "OWNER NAME", controller: onameController, icon: Icons.person_rounded),
                                _AnimatedInputField(label: "OWNER PAN NUMBER", controller: opanController, icon: Icons.credit_card_rounded),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildAnimatedSection(
                            4,
                            _buildSectionCard(
                              "Additional Relief",
                              Icons.add_circle_outline_rounded,
                              [
                                _AnimatedInputField(label: "RELIEF U/S 89", controller: reliefController, icon: Icons.verified_user_rounded),
                                Visibility(
                                  visible: false,
                                  child: Column(
                                    children: [
                                      _AnimatedInputField(label: "EXT 4", controller: ext4Controller, icon: Icons.extension_rounded),
                                      _AnimatedInputField(label: "EXT 5", controller: ext5Controller, icon: Icons.extension_rounded),
                                    ],
                                  ),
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
                curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
              )),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: _AnimatedActionButton(
                      label: "SAVE DEDUCTION DATA",
                      icon: Icons.save_rounded,
                      gradientColors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                      onPressed: _saveData,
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

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children, {int? forceCrossAxisCount}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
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
                  border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isMobile ? 6 : 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(isMobile ? 8 : 12),
                        border: Border.all(color: const Color(0xFFDBEAFE), width: 1.5),
                      ),
                      child: Icon(icon, color: const Color(0xFF2563EB), size: isMobile ? 18 : 22),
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
              Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 24),
                child: LayoutBuilder(
                  builder: (context, innerConstraints) {
                    int crossAxisCount = forceCrossAxisCount ?? (innerConstraints.maxWidth > 800 ? 3 : 2);
                    double spacing = isMobile ? 8.0 : 20.0;
                    double runSpacing = isMobile ? 10.0 : 24.0;
                    double itemWidth = (innerConstraints.maxWidth - ((crossAxisCount - 1) * spacing)) / crossAxisCount;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: runSpacing,
                      children: children.map((child) => SizedBox(width: itemWidth, child: child)).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedInputField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool readOnly;
  final Function(String)? onChanged;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final FocusNode? focusNode;

  const _AnimatedInputField({
    required this.label,
    required this.controller,
    required this.icon,
    this.readOnly = false,
    this.onChanged,
    this.onTap,
    this.suffixIcon,
    this.focusNode,
  });

  @override
  State<_AnimatedInputField> createState() => _AnimatedInputFieldState();
}

class _AnimatedInputFieldState extends State<_AnimatedInputField> {
  bool _isHovered = false;
  FocusNode? _effectiveFocusNode;
  bool _createdOwnFocusNode = false;

  @override
  void initState() {
    super.initState();
    _setupFocusNode();
  }

  @override
  void didUpdateWidget(_AnimatedInputField oldWidget) {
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
    if (_effectiveFocusNode!.hasFocus) {
      if (!widget.readOnly && widget.controller.text == '0') {
        widget.controller.text = '';
        if (widget.onChanged != null) {
          widget.onChanged!('');
        }
      }
    } else {
      if (!widget.readOnly && widget.controller.text.trim().isEmpty) {
        widget.controller.text = '0';
        if (widget.onChanged != null) {
          widget.onChanged!('0');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0.0, _isHovered && !widget.readOnly ? -2.0 : 0.0, 0.0),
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
                  color: const Color(0xFF475569),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                boxShadow: [
                  if (_isHovered && !widget.readOnly)
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                      blurRadius: isMobile ? 8 : 12,
                      offset: Offset(0, isMobile ? 2 : 4),
                    ),
                ],
              ),
              child: TextField(
                focusNode: _effectiveFocusNode,
                readOnly: widget.readOnly,
                controller: widget.controller,
                keyboardType: TextInputType.number,
                onTap: () {
                  if (widget.onTap != null) {
                    widget.onTap!();
                  } else if (!widget.readOnly && widget.controller.text == '0') {
                    widget.controller.text = '';
                    if (widget.onChanged != null) {
                      widget.onChanged!('');
                    }
                  }
                },
                style: TextStyle(
                  color: widget.readOnly ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: widget.readOnly ? FontWeight.w700 : FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: widget.readOnly
                      ? const Color(0xFFF1F5F9)
                      : (_isHovered ? Colors.white : const Color(0xFFF8FAFC)),
                  prefixIcon: Icon(
                    widget.icon,
                    color: widget.readOnly
                        ? const Color(0xFF94A3B8)
                        : (_isHovered ? const Color(0xFF2563EB) : const Color(0xFF94A3B8)),
                    size: isMobile ? 16 : 20,
                  ),
                  suffixIcon: widget.suffixIcon,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 10 : 18,
                    horizontal: isMobile ? 10 : 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: BorderSide(
                      color: _isHovered && !widget.readOnly ? const Color(0xFF93C5FD) : const Color(0xFFCBD5E1),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                  ),
                ),
                onChanged: (value) {
                  String newValue = value;
                  if (!widget.readOnly &&
                      newValue.length > 1 &&
                      newValue.startsWith('0')) {
                    newValue = newValue.replaceFirst(RegExp(r'^0+'), '');
                    if (newValue.isEmpty) newValue = '0';
                  }
                  if (widget.controller.text != newValue) {
                    final cursorPosition = TextSelection.collapsed(offset: newValue.length);
                    widget.controller.value = TextEditingValue(
                      text: newValue,
                      selection: cursorPosition,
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

class _AnimatedActionButtonState extends State<_AnimatedActionButton> with SingleTickerProviderStateMixin {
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
                      color: widget.gradientColors.first.withValues(alpha: _isHovered ? 0.4 : 0.2),
                      blurRadius: _isHovered ? (isMobile ? 12 : 20) : (isMobile ? 6 : 10),
                      offset: Offset(0, isMobile ? 4 : 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, color: Colors.white, size: isMobile ? 18 : 24),
                    SizedBox(width: isMobile ? 6 : 12),
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 13 : 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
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