import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:incometax/date_utils.dart';
import 'package:incometax/shared.dart';

class MainAddPage extends StatefulWidget {
  const MainAddPage({super.key});
  @override
  State<MainAddPage> createState() => _MainAddPageState();
}

class _MainAddPageState extends State<MainAddPage> with SingleTickerProviderStateMixin {
  final biometricIdController = TextEditingController();
  final nameController = TextEditingController();
  final fhNameController = TextEditingController();
  final designationController = TextEditingController();
  final dobController = TextEditingController();
  final doaController = TextEditingController();
  final dortController = TextEditingController();
  String? groupController;
  String? categoryController;
  String? mincrementController;
  String? sexController;
  final addressController = TextEditingController();
  final aadhaarController = TextEditingController(text: '0');
  final mobileController = TextEditingController(text: '0');
  final accountController = TextEditingController(text: '0');
  final branchController = TextEditingController();
  final micrController = TextEditingController(text: '0');
  final ifscController = TextEditingController();
  final panController = TextEditingController();
  final payScaleController = TextEditingController();
  final levelController = TextEditingController();
  final gpfNoController = TextEditingController(text: '0');
  final npsNoController = TextEditingController(text: '0');
  final epfNoController = TextEditingController(text: '0');
  final esiNoController = TextEditingController(text: '0');
  final emailController = TextEditingController();
  final cycleNoController = TextEditingController();
  final voterIdController = TextEditingController();
  final dojoController = TextEditingController();
  String? placeController;
  List<String> placeOptions = [''];
  String? bloodGroupController;
  String fhTypeController = 'FATHER';
  final emergencyNoController = TextEditingController(text: '0');
  final nicEmailController = TextEditingController();
  final dornController = TextEditingController();
  final educationController = TextEditingController();
  final dotController = TextEditingController();
  String? potController;
  final dodController = TextEditingController();
  String? empTypeController;
  final otherEmpTypeController = TextEditingController();
  final bankNameController = TextEditingController();

  String? npschk = '0', gpfchk = '0', epfchk = '0', esichk = '0';

  final DatabaseReference database = FirebaseDatabase.instance.ref();
  late DatabaseReference bioRef = database.child(sharedData.userPlace);

  List<String> month = ['mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sept', 'oct', 'nov', 'dec', 'jan', 'feb'];

  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _entranceController.forward();
    _fetchPlaces();
  }

  Future<void> _fetchPlaces() async {
    try {
      final placesSnap = await database.child(sharedData.userPlace).child('places').once();
      final mainSnap = await database.child(sharedData.userPlace).child('maindata').once();

      final Set<String> placesSet = {};

      if (placesSnap.snapshot.exists && placesSnap.snapshot.value != null) {
        final data = placesSnap.snapshot.value;
        if (data is Map) {
          for (final v in data.values) {
            if (v != null && v.toString().trim().isNotEmpty) {
              placesSet.add(v.toString().trim().toUpperCase());
            }
          }
        }
      }

      if (mainSnap.snapshot.exists && mainSnap.snapshot.value != null) {
        final mainMap = mainSnap.snapshot.value as Map;
        for (final rec in mainMap.values) {
          if (rec is Map && rec['place'] != null && rec['place'].toString().trim().isNotEmpty) {
            placesSet.add(rec['place'].toString().trim().toUpperCase());
          }
        }
      }

      final sortedList = placesSet.toList()..sort();

      if (mounted) {
        setState(() {
          placeOptions = ['', ...sortedList];
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _entranceController.dispose();
    biometricIdController.dispose();
    nameController.dispose();
    fhNameController.dispose();
    designationController.dispose();
    dobController.dispose();
    doaController.dispose();
    dortController.dispose();
    addressController.dispose();
    aadhaarController.dispose();
    mobileController.dispose();
    accountController.dispose();
    branchController.dispose();
    micrController.dispose();
    ifscController.dispose();
    panController.dispose();
    payScaleController.dispose();
    levelController.dispose();
    gpfNoController.dispose();
    npsNoController.dispose();
    epfNoController.dispose();
    esiNoController.dispose();
    emailController.dispose();
    cycleNoController.dispose();
    voterIdController.dispose();
    dojoController.dispose();
    emergencyNoController.dispose();
    nicEmailController.dispose();
    dornController.dispose();
    educationController.dispose();
    dotController.dispose();
    dodController.dispose();
    otherEmpTypeController.dispose();
    bankNameController.dispose();
    super.dispose();
  }

  void addData() async {
    if (checkYearFrozenAndShowDialog(context)) return;
    if (biometricIdController.text.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Biometric ID cannot be blank."),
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
    if (dobController.text.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Date of Birth cannot be blank."),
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
    if (dortController.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Date of Retirement cannot be blank."),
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

    final dateCheckMap = {
      'Date of Birth': dobController.text,
      'Date of Death': dodController.text,
      'Date of Appointment': doaController.text,
      'Date of Retirement': dortController.text,
      'Date of Joining Office': dojoController.text,
      'Date of Resignation': dornController.text,
      'Date of Transfer': dotController.text,
    };

    for (var entry in dateCheckMap.entries) {
      final text = entry.value.trim();
      if (text.isNotEmpty && !isValidDateDDMMYYYY(text)) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Invalid Date"),
            content: Text("${entry.key} ($text) is invalid. Please enter a valid date in DD-MM-YYYY format."),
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
    if (gpfNoController.text != '0' && npsNoController.text != '0') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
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
      return;
    }

    final finalEmpType = (empTypeController == 'OTHER')
        ? otherEmpTypeController.text.trim().toUpperCase()
        : (empTypeController ?? '');

    if (empTypeController == 'OTHER' && finalEmpType.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Please enter custom Employee Type."),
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: 300,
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
                Text(
                  "Adding...",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    _getGpfNps();
    try {
      await bioRef.child('maindata').child(biometricIdController.text.trim()).set({
        'biometricid': biometricIdController.text,
        'name': nameController.text,
        'fhtype': fhTypeController,
        'fhname': fhNameController.text,
        'designation': designationController.text,
        'dob': dobController.text,
        'doa': doaController.text,
        'dort': dortController.text,
        'group': groupController,
        'category': categoryController,
        'mincrement': mincrementController,
        'sex': sexController,
        'address': addressController.text,
        'aadhaarno': aadhaarController.text,
        'mobileno': mobileController.text,
        'accountno': accountController.text,
        'branch': branchController.text,
        'micrno': micrController.text,
        'ifsc': ifscController.text,
        'panno': panController.text,
        'payscale': payScaleController.text,
        'level': levelController.text,
        'gpfno': gpfNoController.text,
        'npsno': npsNoController.text,
        'epfno': epfNoController.text,
        'esino': esiNoController.text,
        'emailid': emailController.text,
        'cycleno': cycleNoController.text,
        'voterid': voterIdController.text,
        'dojo': dojoController.text,
        'place': placeController ?? '',
        'bloodgrp': bloodGroupController,
        'emergencyno': emergencyNoController.text,
        'nicemailid': nicEmailController.text,
        'dorn': dornController.text,
        'education': educationController.text,
        'dot': dotController.text,
        'pot': (dotController.text.trim().isNotEmpty) ? (potController ?? '') : '',
        'dod': dodController.text,
        'emptype': finalEmpType,
        'bname': bankNameController.text,
      });
      for (String months in month) {
        await bioRef.child('monthdata').child(months).child(biometricIdController.text.trim()).set({
          'biometricid': biometricIdController.text,
          'name': nameController.text,
          'designation': designationController.text,
          'bp': '0',
          'da': '0',
          'hra': '0',
          'npa': '0',
          'splpay': '0',
          'conv': '0',
          'pg': '0',
          'annual': '0',
          'uniform': '0',
          'nursing': '0',
          'ta': '0',
          'daonta': '0',
          'medical': '0',
          'dirt': '0',
          'washing': '0',
          'tb': '0',
          'night': '0',
          'drive': '0',
          'cycle': '0',
          'pca': '0',
          'ot': '0',
          'daext1': '0',
          'daext2': '0',
          'daext3': '0',
          'daext4': '0',
          'gross': '0',
          'incometax': '0',
          'gis': '0',
          'gpf': '0',
          'nps': '0',
          'slf': '0',
          'society': '0',
          'recovery': '0',
          'wf': '0',
          'other': '0',
          'ddext1': '0',
          'ddext2': '0',
          'ddext3': '0',
          'ddext4': '0',
          'totalded': '0',
          'netsalary': '0',
          'dap': '1',
          'hrap': '1',
          'tap': '1',
          'npap': '0',
          'gpfchk': gpfchk,
          'npschk': npschk,
          'epfchk': epfchk,
          'esichk': esichk,
        });
      }
      await bioRef.child('arrdata').child(biometricIdController.text.trim()).set({
        'biometricid': biometricIdController.text,
        'name': nameController.text,

        // Q1 (MM)
        'mmda': '0', 'mmhra': '0', 'mmdaonta': '0', 'mmpca': '0', 'mmnpa': '0', 'mmtution': '0',
        'mmsplpay': '0', 'mmconv': '0', 'mmpg': '0', 'mmannual': '0', 'mmuniform': '0', 'mmnursing': '0', 'mmmedical': '0', 'mmdirt': '0', 'mmtb': '0', 'mmnight': '0', 'mmdrive': '0', 'mmcycle': '0', 'mmot': '0', 'mmwashing': '0',
        'mmother': '0', 'mmext1': '0', 'mmext2': '0', 'mmext3': '0',

        // Q2 (JA)
        'jada': '0', 'jahra': '0', 'jadaonta': '0', 'japca': '0', 'janpa': '0', 'jatution': '0',
        'jasplpay': '0', 'jaconv': '0', 'japg': '0', 'jaannual': '0', 'jauniform': '0', 'janursing': '0', 'jamedical': '0', 'jadirt': '0', 'jatb': '0', 'janight': '0', 'jadrive': '0', 'jacycle': '0', 'jaot': '0', 'jawashing': '0',
        'jaother': '0', 'jaext1': '0', 'jaext2': '0', 'jaext3': '0',

        // Q3 (SN)
        'snda': '0', 'snhra': '0', 'sndaonta': '0', 'snpca': '0', 'snnpa': '0', 'sntution': '0',
        'snsplpay': '0', 'snconv': '0', 'snpg': '0', 'snannual': '0', 'snuniform': '0', 'snnursing': '0', 'snmedical': '0', 'sndirt': '0', 'sntb': '0', 'snight': '0', 'sndrive': '0', 'sncycle': '0', 'snot': '0', 'snwashing': '0',
        'snother': '0', 'snext1': '0', 'snext2': '0', 'snext3': '0',

        // Q4 (DF)
        'dfda': '0', 'dfhra': '0', 'dfdaonta': '0', 'dfpca': '0', 'dfnpa': '0', 'dftution': '0',
        'dfsplpay': '0', 'dfconv': '0', 'dfpg': '0', 'dfannual': '0', 'dfuniform': '0', 'dfnursing': '0', 'dfmedical': '0', 'dfdirt': '0', 'dftb': '0', 'dfnight': '0', 'dfdrive': '0', 'dfcycle': '0', 'dfot': '0', 'dfwashing': '0',
        'dfother': '0', 'dfext1': '0', 'dfext2': '0', 'dfext3': '0',

        'bonus': '0',
        'previnc': '0',
        'prevtax': '0',
        'ltc': '0',
        'leave_encashment': '0',
      });
      await bioRef.child('deddata').child(biometricIdController.text.trim()).set({
        'biometricid': biometricIdController.text,
        'name': nameController.text,
        'hrr': '0',
        'oname': '',
        'opan': '',
        'po': '0',
        'ppf': '0',
        'lic': '0',
        'hlp': '0',
        'hli': '0',
        '80g': '0',
        'tution': '0',
        'cea': '0',
        'fd': '0',
        'nsc': '0',
        '80c': '0',
        'ulip': '0',
        '80ccd1': '0',
        'gpf': '0',
        'gis': '0',
        'elss': '0',
        'ssy': '0',
        '80ccdnps': '0',
        '80d': '0',
        '80dp': '0',
        '80dps': '0',
        '80u': '0',
        '80e': '0',
        'relief': '0',
        '80ee': '0',
        'rpaid': '0',
        'taexem': '0',
        'other': '0',
        '80ccd2': '0',
        'totalsav': '0',
        'maxsav': '0',
        'htype': 'SELF',
        'rent': '0',
        'ext3': '0',
        'ext4': '0',
        'ext5': '0',
      });

      if (mounted) {
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.green),
                SizedBox(width: 8),
                Text("Success"),
              ],
            ),
            content: const Text(
              "Employee data has been successfully added.",
              style: TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.error_rounded, color: Colors.red),
                SizedBox(width: 8),
                Text("Error"),
              ],
            ),
            content: Text(
              "Failed to add data: \n$error",
              style: const TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        );
      }
    }
  }

  void _getGpfNps() {
    if (empTypeController == 'REGULAR') {
      if (npsNoController.text.trim() == '0' && gpfNoController.text.trim() != '0') {
        npschk = '0';
        gpfchk = '1';
      } else if (gpfNoController.text.trim() == '0' && npsNoController.text.trim() != '0') {
        npschk = '1';
        gpfchk = '0';
      } else {
        npschk = '0';
        gpfchk = '0';
      }
    }
    if (epfNoController.text.trim() != '0') {
      epfchk = '1';
    }
    if (esiNoController.text.trim() != '0') {
      esichk = '1';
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
      backgroundColor: const Color(0xFFF4F7FB),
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
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "New Employee",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Complete the registration form below",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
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
                      child: Builder(
                        builder: (context) {
                          final isMobile = MediaQuery.of(context).size.width < 600;

                          return ListView(
                            padding: EdgeInsets.fromLTRB(
                              isMobile ? 10 : 16,
                              isMobile ? 8 : 8,
                              isMobile ? 10 : 16,
                              120,
                            ),
                            physics: const BouncingScrollPhysics(),
                            children: [
                              _buildAnimatedSection(
                                0,
                                _buildSectionCard(
                                  "Identity & Personal Information",
                                  Icons.person_rounded,
                                  _buildMobileItems([
                                    AnimatedInputField(label: "BIOMETRIC ID *", controller: biometricIdController, icon: Icons.fingerprint_rounded),
                                    AnimatedInputField(label: "NAME", controller: nameController, icon: Icons.person_outline_rounded),
                                    [
                                      AnimatedDropdownField(
                                        label: "RELATIONSHIP TYPE",
                                        currentValue: fhTypeController,
                                        items: const ['FATHER', 'HUSBAND'],
                                        icon: Icons.family_restroom_rounded,
                                        onChanged: (v) => setState(() => fhTypeController = v ?? 'FATHER'),
                                      ),
                                      AnimatedInputField(
                                        label: fhTypeController == 'HUSBAND' ? "HUSBAND NAME" : "FATHER NAME",
                                        controller: fhNameController,
                                        icon: Icons.people_alt_rounded,
                                      ),
                                    ],
                                    AnimatedInputField(label: "DATE OF BIRTH *", controller: dobController, icon: Icons.cake_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    AnimatedInputField(label: "DATE OF DEATH", controller: dodController, icon: Icons.event_busy_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    [
                                      AnimatedDropdownField(label: "BLOOD GROUP", currentValue: bloodGroupController, items: const ['', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'], icon: Icons.bloodtype_rounded, onChanged: (v) => setState(() => bloodGroupController = v)),
                                      AnimatedDropdownField(label: "SEX", currentValue: sexController, items: const ['', 'MALE', 'FEMALE', 'TRANSGENDER'], icon: Icons.wc_rounded, onChanged: (v) => setState(() => sexController = v)),
                                    ],
                                    AnimatedInputField(label: "EDUCATION QUALIFICATION", controller: educationController, icon: Icons.school_rounded),
                                  ], isMobile),
                                ),
                              ),
                              SizedBox(height: isMobile ? 12 : 24),
                              _buildAnimatedSection(
                                1,
                                _buildSectionCard(
                                  "Employment Details",
                                  Icons.work_rounded,
                                  _buildMobileItems([
                                    AnimatedInputField(label: "DESIGNATION", controller: designationController, icon: Icons.badge_rounded),
                                    [
                                      AnimatedDropdownField(
                                        label: "EMPLOYEE TYPE",
                                        currentValue: empTypeController,
                                        items: const ['', 'REGULAR', 'CONTRACTUAL', 'DAILY WAGER', 'OUTSOURCED', 'OTHER'],
                                        icon: Icons.work_outline_rounded,
                                        onChanged: (v) => setState(() {
                                          empTypeController = v;
                                          if (v != 'OTHER') {
                                            otherEmpTypeController.clear();
                                          }
                                        }),
                                      ),
                                      AnimatedDropdownField(label: "GROUP", currentValue: groupController, items: const ['', 'A', 'B', 'C', 'D'], icon: Icons.group_work_rounded, onChanged: (v) => setState(() => groupController = v)),
                                    ],
                                    if (empTypeController == 'OTHER')
                                      AnimatedInputField(label: "SPECIFY OTHER EMPLOYEE TYPE", controller: otherEmpTypeController, icon: Icons.work_outline_rounded),
                                    AnimatedDropdownField(label: "CATEGORY", currentValue: categoryController, items: const ['', 'GENERAL', 'SC', 'ST', 'OBC'], icon: Icons.category_rounded, onChanged: (v) => setState(() => categoryController = v)),
                                    AnimatedInputField(label: "DATE OF APPOINTMENT", controller: doaController, icon: Icons.event_available_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    AnimatedInputField(label: "DATE OF RETIREMENT *", controller: dortController, icon: Icons.event_busy_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    AnimatedInputField(label: "DATE OF JOINING OFFICE", controller: dojoController, icon: Icons.login_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    AnimatedInputField(label: "DATE OF RESIGNATION", controller: dornController, icon: Icons.logout_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()]),
                                    AnimatedInputField(label: "DATE OF TRANSFER", controller: dotController, icon: Icons.event_rounded, keyboardType: TextInputType.number, inputFormatters: [DateInputFormatter()], onChanged: (_) => setState(() {})),
                                    if (dotController.text.trim().isNotEmpty)
                                      AnimatedDropdownField(label: "PLACE OF TRANSFER", currentValue: potController, items: placeOptions, icon: Icons.transfer_within_a_station_rounded, onChanged: (v) => setState(() => potController = v)),
                                    AnimatedDropdownField(label: "PLACE OF DUTY", currentValue: placeController, items: placeOptions, icon: Icons.place_rounded, onChanged: (v) => setState(() => placeController = v)),
                                    [
                                      AnimatedInputField(label: "PAY SCALE", controller: payScaleController, icon: Icons.payments_rounded),
                                      AnimatedInputField(label: "LEVEL", controller: levelController, icon: Icons.trending_up_rounded),
                                    ],
                                    AnimatedDropdownField(label: "INCREMENT MONTH", currentValue: mincrementController, items: const ['', 'JULY', 'JANUARY'], icon: Icons.event_note_rounded, onChanged: (v) => setState(() => mincrementController = v)),
                                  ], isMobile),
                                ),
                              ),
                              SizedBox(height: isMobile ? 12 : 24),
                              _buildAnimatedSection(
                                2,
                                _buildSectionCard(
                                  "Contact & Address",
                                  Icons.contact_phone_rounded,
                                  _buildMobileItems([
                                    [
                                      AnimatedInputField(label: "MOBILE NUMBER", controller: mobileController, icon: Icons.phone_android_rounded, keyboardType: TextInputType.number, inputFormatters: [MobileNumberFormatter()]),
                                      AnimatedInputField(label: "EMERGENCY NUMBER", controller: emergencyNoController, icon: Icons.emergency_rounded, keyboardType: TextInputType.number, inputFormatters: [MobileNumberFormatter()]),
                                    ],
                                    AnimatedInputField(label: "EMAIL ID", controller: emailController, icon: Icons.email_rounded),
                                    AnimatedInputField(label: "NIC EMAIL ID", controller: nicEmailController, icon: Icons.alternate_email_rounded),
                                    AnimatedInputField(label: "ADDRESS", controller: addressController, icon: Icons.home_rounded),
                                  ], isMobile),
                                ),
                              ),
                              SizedBox(height: isMobile ? 12 : 24),
                              _buildAnimatedSection(
                                3,
                                _buildSectionCard(
                                  "Bank & Financial Info",
                                  Icons.account_balance_rounded,
                                  _buildMobileItems([
                                    AnimatedInputField(label: "BANK NAME", controller: bankNameController, icon: Icons.account_balance_rounded),
                                    AnimatedInputField(label: "BRANCH", controller: branchController, icon: Icons.store_rounded),
                                    AnimatedInputField(label: "ACCOUNT NUMBER", controller: accountController, icon: Icons.account_balance_wallet_rounded),
                                    [
                                      AnimatedInputField(label: "IFSC CODE", controller: ifscController, icon: Icons.account_tree_rounded),
                                      AnimatedInputField(label: "MICR NUMBER", controller: micrController, icon: Icons.numbers_rounded),
                                    ],
                                  ], isMobile),
                                ),
                              ),
                              SizedBox(height: isMobile ? 12 : 24),
                              _buildAnimatedSection(
                                4,
                                _buildSectionCard(
                                  "Identifications & Accounts",
                                  Icons.assignment_ind_rounded,
                                  [
                                    AnimatedInputField(label: "AADHAAR NUMBER", controller: aadhaarController, icon: Icons.fingerprint_rounded),
                                    AnimatedInputField(label: "PAN NUMBER", controller: panController, icon: Icons.credit_card_rounded),
                                    AnimatedInputField(label: "VOTER ID", controller: voterIdController, icon: Icons.how_to_vote_rounded),
                                    AnimatedInputField(label: "VEHICLE NUMBER", controller: cycleNoController, icon: Icons.directions_car_rounded),
                                    AnimatedInputField(label: "GPF NUMBER", controller: gpfNoController, icon: Icons.savings_rounded),
                                    AnimatedInputField(label: "NPS NUMBER", controller: npsNoController, icon: Icons.account_balance_wallet_rounded),
                                    AnimatedInputField(label: "EPF NUMBER", controller: epfNoController, icon: Icons.volunteer_activism_rounded),
                                    AnimatedInputField(label: "ESI NUMBER", controller: esiNoController, icon: Icons.health_and_safety_rounded),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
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
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: _AnimatedSaveButton(onPressed: addData),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF64748B).withValues(alpha: 0.06),
                blurRadius: isMobile ? 12 : 20,
                offset: Offset(0, isMobile ? 4 : 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 12 : 20,
                ),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isMobile ? 8 : 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
                      ),
                      child: Icon(icon, color: const Color(0xFF2563EB), size: isMobile ? 18 : 24),
                    ),
                    SizedBox(width: isMobile ? 12 : 16),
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
                padding: EdgeInsets.all(isMobile ? 12 : 24),
                child: LayoutBuilder(
                  builder: (context, innerConstraints) {
                    int crossAxisCount = innerConstraints.maxWidth > 800
                        ? 3
                        : (innerConstraints.maxWidth > 450 ? 2 : 1);
                    double spacing = isMobile ? 12.0 : 20.0;
                    double runSpacing = isMobile ? 12.0 : 24.0;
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

  List<Widget> _buildMobileItems(List<dynamic> items, bool isMobile) {
    if (!isMobile) {
      List<Widget> result = [];
      for (var item in items) {
        if (item is List<Widget>) {
          result.addAll(item);
        } else if (item is Widget) {
          result.add(item);
        }
      }
      return result;
    }

    List<Widget> result = [];
    for (var item in items) {
      if (item is List<Widget> && item.length == 2) {
        result.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: item[0]),
              const SizedBox(width: 8),
              Expanded(child: item[1]),
            ],
          ),
        );
      } else if (item is Widget) {
        result.add(item);
      }
    }
    return result;
  }
}

class AnimatedInputField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool? isDatePicker;
  final FocusNode? focusNode;

  const AnimatedInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
    this.onChanged,
    this.isDatePicker,
    this.focusNode,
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
    final isNumberField = widget.keyboardType == TextInputType.number ||
        widget.keyboardType == const TextInputType.numberWithOptions(signed: true, decimal: true) ||
        widget.keyboardType == const TextInputType.numberWithOptions(decimal: true);

    if (_effectiveFocusNode!.hasFocus) {
      if (isNumberField && !_isDateField && widget.controller.text == '0') {
        widget.controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.controller.text.length,
        );
      }
    } else {
      if (isNumberField && !_isDateField && widget.controller.text.trim().isEmpty) {
        widget.controller.text = '0';
      }
    }
  }

  bool get _isDateField =>
      widget.isDatePicker == true ||
      widget.label.toUpperCase().contains('DATE') ||
      widget.label.toUpperCase().contains('DOB') ||
      widget.label.toUpperCase().contains('DOA') ||
      widget.label.toUpperCase().contains('DORT') ||
      widget.label.toUpperCase().contains('DOJO') ||
      widget.label.toUpperCase().contains('DORN') ||
      widget.label.toUpperCase().contains('DOT') ||
      widget.label.toUpperCase().contains('DOD');

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0.0, _isHovered ? -2.0 : 0.0, 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: isMobile ? 3 : 8),
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  text: widget.label.endsWith(' *') ? widget.label.substring(0, widget.label.length - 2) : widget.label,
                  style: TextStyle(
                    fontSize: isMobile ? 11 : 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF475569),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    if (widget.label.endsWith(' *'))
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w900),
                      ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                boxShadow: [
                  if (_isHovered)
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                      blurRadius: isMobile ? 8 : 12,
                      offset: Offset(0, isMobile ? 2 : 4),
                    ),
                ],
              ),
              child: TextField(
                focusNode: _effectiveFocusNode,
                keyboardType: widget.keyboardType,
                inputFormatters: [
                  if (!_isDateField) UpperCaseTextFormatter(),
                  ...widget.inputFormatters,
                ],
                controller: widget.controller,
                onTap: () {
                  if (!_isDateField &&
                      widget.keyboardType == TextInputType.number &&
                      widget.controller.text == '0') {
                    widget.controller.selection = TextSelection(
                      baseOffset: 0,
                      extentOffset: widget.controller.text.length,
                    );
                  }
                },
                onEditingComplete: () {
                  if (_isDateField && widget.controller.text.isNotEmpty) {
                    widget.controller.text = formatToDDMMYYYY(widget.controller.text);
                    if (widget.onChanged != null) {
                      widget.onChanged!(widget.controller.text);
                    }
                  }
                },
                style: TextStyle(
                  color: const Color(0xFF0F172A),
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _isHovered ? Colors.white : const Color(0xFFF8FAFC),
                  prefixIcon: Icon(
                    widget.icon,
                    color: _isHovered ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                    size: isMobile ? 16 : 20,
                  ),
                  prefixIconConstraints: isMobile
                      ? const BoxConstraints(minWidth: 32, minHeight: 32)
                      : null,
                  suffixIcon: _isDateField
                      ? IconButton(
                          icon: Icon(
                            Icons.calendar_month_rounded,
                            color: _isHovered ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                            size: isMobile ? 18 : 22,
                          ),
                          tooltip: "Select Date",
                          onPressed: () {
                            selectDateDDMMYYYY(
                              context,
                              widget.controller,
                              onChanged: widget.onChanged,
                            );
                          },
                        )
                      : null,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 10 : 18,
                    horizontal: isMobile ? 8 : 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: BorderSide(
                      color: _isHovered ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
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
                  if (!_isDateField &&
                      widget.keyboardType == TextInputType.number &&
                      newValue.length > 1 &&
                      newValue.startsWith('0')) {
                    newValue = newValue.replaceFirst(RegExp(r'^0+'), '');
                    if (newValue.isEmpty) newValue = '0';
                  }
                  if (widget.controller.text != newValue) {
                    TextSelection currentSelection = widget.controller.selection;
                    if (currentSelection.baseOffset > newValue.length || currentSelection.extentOffset > newValue.length) {
                      currentSelection = TextSelection.collapsed(offset: newValue.length);
                    }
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

class AnimatedDropdownField extends StatefulWidget {
  final String label;
  final String? currentValue;
  final List<String> items;
  final IconData icon;
  final void Function(String?) onChanged;

  const AnimatedDropdownField({
    super.key,
    required this.label,
    required this.currentValue,
    required this.items,
    required this.icon,
    required this.onChanged,
  });

  @override
  State<AnimatedDropdownField> createState() => _AnimatedDropdownFieldState();
}

class _AnimatedDropdownFieldState extends State<AnimatedDropdownField> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    final Set<String> dropdownItemsSet = {};
    for (var item in widget.items) {
      dropdownItemsSet.add(item);
    }
    if (widget.currentValue != null && widget.currentValue!.trim().isNotEmpty) {
      dropdownItemsSet.add(widget.currentValue!.trim().toUpperCase());
    }
    final List<String> dropdownItems = dropdownItemsSet.toList();
    final String? selectedVal = (widget.currentValue != null && widget.currentValue!.trim().isNotEmpty)
        ? widget.currentValue!.trim().toUpperCase()
        : (dropdownItemsSet.contains('') ? '' : null);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0.0, _isHovered ? -2.0 : 0.0, 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: isMobile ? 3 : 8),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF475569),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                boxShadow: [
                  if (_isHovered)
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                      blurRadius: isMobile ? 8 : 12,
                      offset: Offset(0, isMobile ? 2 : 4),
                    ),
                ],
              ),
              child: DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: selectedVal,
                icon: Icon(
                  Icons.unfold_more_rounded,
                  color: _isHovered ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                  size: isMobile ? 18 : 24,
                ),
                style: TextStyle(
                  color: const Color(0xFF0F172A),
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _isHovered ? Colors.white : const Color(0xFFF8FAFC),
                  prefixIcon: Icon(
                    widget.icon,
                    color: _isHovered ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                    size: isMobile ? 16 : 20,
                  ),
                  prefixIconConstraints: isMobile
                      ? const BoxConstraints(minWidth: 32, minHeight: 32)
                      : null,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 10 : 18,
                    horizontal: isMobile ? 8 : 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: BorderSide(
                      color: _isHovered ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                  ),
                ),
                items: dropdownItems.map<DropdownMenuItem<String?>>((String value) {
                  return DropdownMenuItem<String?>(
                    value: value,
                    child: Text(
                      value.isEmpty ? "SELECT" : value,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: widget.onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSaveButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _AnimatedSaveButton({required this.onPressed});

  @override
  State<_AnimatedSaveButton> createState() => _AnimatedSaveButtonState();
}

class _AnimatedSaveButtonState extends State<_AnimatedSaveButton> with SingleTickerProviderStateMixin {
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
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
                height: isMobile ? 48 : 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isHovered
                        ? [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)]
                        : [const Color(0xFF2563EB), const Color(0xFF1E40AF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: _isHovered ? 0.4 : 0.2),
                      blurRadius: _isHovered ? (isMobile ? 12 : 20) : (isMobile ? 6 : 10),
                      offset: Offset(0, isMobile ? 4 : 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded, color: Colors.white, size: isMobile ? 20 : 24),
                    const SizedBox(width: 10),
                    Text(
                      "SAVE EMPLOYEE DATA",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 14 : 16,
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

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class MobileNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String newText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (newText.length > 10) {
      newText = newText.substring(0, 10);
    }
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}