// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'home.dart';
import 'shared.dart';
import 'admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

const List<String> kAppFontFallback = [
  'NotoSans',
  'Noto Sans',
  'NotoSansDevanagari',
  'Noto Sans Devanagari',
  'NotoEmoji',
  'Noto Color Emoji',
  'MaterialIcons',
  'Roboto',
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const defaultFallback = kAppFontFallback;
    const defaultFontFamily = 'NotoSans';

    final baseTextTheme = Typography.material2021(platform: TargetPlatform.android).black;

    final customTextTheme = baseTextTheme.apply(
      fontFamily: defaultFontFamily,
      fontFamilyFallback: defaultFallback,
    );

    return MaterialApp(
      title: 'Income Tax Calculator',
      debugShowCheckedModeBanner: false,
      locale: const Locale('en', 'GB'),
      supportedLocales: const [
        Locale('en', 'GB'),
        Locale('en', 'IN'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: defaultFontFamily,
        fontFamilyFallback: defaultFallback,
        textTheme: customTextTheme,
        primaryTextTheme: customTextTheme,
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          hintStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          prefixStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          suffixStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          counterStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          errorStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
        ),
        dialogTheme: const DialogThemeData(
          titleTextStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
          contentTextStyle: TextStyle(fontFamily: defaultFontFamily, fontFamilyFallback: defaultFallback),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const LoginPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEFF6FF),
              Color(0xFFDBEAFE),
              Color(0xFFBFDBFE),
            ],
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        size: 80,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Income Tax\nCalculator',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E3A8A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 48),
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                        strokeWidth: 3,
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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isHovered = false;
  bool _isLoading = false;

  late String selectedYear;
  late List<String> yearOptions;
  static const String customYearOptionKey = '+ Custom Year...';

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _initYearOptions() {
    DateTime now = DateTime.now();
    int currentYearNum = now.year;
    int startYear = now.month >= 3 ? currentYearNum : currentYearNum - 1;
    String currentFy = '$startYear-${(startYear + 1).toString().substring(2)}';

    yearOptions = [currentFy, customYearOptionKey];
    selectedYear = currentFy;
  }

  @override
  void initState() {
    super.initState();

    _initYearOptions();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic)),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _login() async {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showCustomDialog('Required Fields', 'Please enter your username and password to continue.', Icons.warning_rounded, const Color(0xFFF59E0B));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final databaseRef = FirebaseDatabase.instance.ref();

      // Check Admin Login (case-insensitive username & password)
      if (username.trim().toLowerCase() == 'admin') {
        final adminPassSnap = await databaseRef.child('_admin/credentials/password').get();
        String activeAdminPassword = 'admin';
        if (adminPassSnap.exists && adminPassSnap.value != null && adminPassSnap.value.toString().isNotEmpty) {
          activeAdminPassword = adminPassSnap.value.toString();
        }

        if (password.trim().toLowerCase() == activeAdminPassword.trim().toLowerCase()) {
          sharedData.isAdmin = true;
          sharedData.adminUsername = 'admin';
          sharedData.ccurrentYear = selectedYear;
          sharedData.isYearFrozen = false;

          if (mounted) {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const AdminDashboardPage(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            );
          }
          return;
        } else {
          _showCustomDialog('Access Denied', 'The admin password you entered is incorrect.', Icons.lock_outline_rounded, const Color(0xFFEF4444));
          return;
        }
      }

      // Normal User Login (Case-insensitive Login ID search & password comparison)
      final yearSnap = await databaseRef.child(selectedYear).get();
      if (yearSnap.exists && yearSnap.value is Map) {
        Map yearMap = yearSnap.value as Map;
        String enteredUnameLower = username.trim().toLowerCase();

        String? matchedUserKey;
        Map<String, dynamic>? matchedUserMap;

        yearMap.forEach((userKey, userVal) {
          String keyStr = userKey.toString();
          if (keyStr == '_admin' || keyStr == '_metadata' || keyStr == 'frozen_years' || keyStr == 'frozen_users') return;

          if (userVal is Map) {
            Map userNodeMap = userVal;
            Map? profileMap;

            if (userNodeMap.containsKey(keyStr) && userNodeMap[keyStr] is Map) {
              profileMap = userNodeMap[keyStr] as Map;
            } else {
              userNodeMap.forEach((k, v) {
                if (v is Map && (v.containsKey('password') || v.containsKey('zone') || v.containsKey('username'))) {
                  profileMap = v;
                }
              });
            }

            String storedUsername = profileMap?['username']?.toString() ?? keyStr;
            if (storedUsername.trim().toLowerCase() == enteredUnameLower || keyStr.trim().toLowerCase() == enteredUnameLower) {
              matchedUserKey = keyStr;
              if (profileMap != null) {
                matchedUserMap = Map<String, dynamic>.from(profileMap!);
              } else if (userNodeMap.containsKey(keyStr) && userNodeMap[keyStr] is Map) {
                matchedUserMap = Map<String, dynamic>.from(userNodeMap[keyStr] as Map);
              }
            }
          }
        });

        if (matchedUserKey != null && matchedUserMap != null) {
          String storedPassword = matchedUserMap!['password']?.toString() ?? '';
          String storedZone = matchedUserMap!['zone']?.toString() ?? '';
          String actualUsername = matchedUserMap!['username']?.toString() ?? matchedUserKey!;

          if (password.trim().toLowerCase() == storedPassword.trim().toLowerCase()) {
            sharedData.userPlace = '$selectedYear/$actualUsername';
            sharedData.ccurrentYear = selectedYear;
            sharedData.zone = storedZone;
            sharedData.isAdmin = false;

            sharedData.isYearFrozen = await checkDatabaseFreezeStatus(
              username: actualUsername,
              year: selectedYear,
            );

            if (mounted) {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const HomePage(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            }
          } else {
            _showCustomDialog('Access Denied', 'The password you entered is incorrect.', Icons.lock_outline_rounded, const Color(0xFFEF4444));
          }
        } else {
          _showCustomDialog('Account Not Found', 'We could not find an account with that username for the selected year.', Icons.person_off_rounded, const Color(0xFFEF4444));
        }
      } else {
        _showCustomDialog('Account Not Found', 'We could not find any accounts for the selected year.', Icons.person_off_rounded, const Color(0xFFEF4444));
      }
    } catch (e) {
      _showCustomDialog('Connection Error', 'Something went wrong. Please check your connection and try again.', Icons.wifi_off_rounded, const Color(0xFFEF4444));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showCustomDialog(String title, String message, IconData icon, Color iconColor) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width > 900 ? 700 : 500,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 40.0,
                  offset: Offset(0.0, 20.0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 48),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Ok',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showForgetPasswordDialog() {
    _showCustomDialog(
      'Forgot Password',
      'Please contact administrator',
      Icons.mark_email_read_rounded,
      const Color(0xFF2563EB),
    );
  }

  void _showCustomYearDialog() {
    final TextEditingController customYearController = TextEditingController();
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.edit_calendar_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 10),
                  Text('Custom Financial Year'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter a custom financial year (Format: YYYY-YY):',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: customYearController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'e.g. 2021-22 or 2028-29',
                      errorText: dialogError,
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: () {
                    String input = customYearController.text.trim();
                    if (input.isEmpty) {
                      setDialogState(() {
                        dialogError = 'Please enter a financial year.';
                      });
                      return;
                    }
                    if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(input)) {
                      setDialogState(() {
                        dialogError = 'Invalid format. Example: 2023-24';
                      });
                      return;
                    }

                    setState(() {
                      if (!yearOptions.contains(input)) {
                        yearOptions.insert(yearOptions.length - 1, input);
                      }
                      selectedYear = input;
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Apply Year'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1E3A8A),
                  Color(0xFF2563EB),
                  Color(0xFF3B82F6),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -100,
                  left: -100,
                  child: Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -150,
                  right: -50,
                  child: Container(
                    width: 500,
                    height: 500,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(60.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.account_balance_rounded, size: 60, color: Colors.white),
                        ),
                        const SizedBox(height: 40),
                        const Text(
                          'Manage Your\nTaxes Effortlessly.',
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Secure, fast, and highly accurate calculations for the modern year.',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.blue.shade100,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Center(
            child: SingleChildScrollView(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    width: 480,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 64),
                    child: _buildForm(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEFF6FF),
            Color(0xFFF8FAFC),
          ],
          stops: [0.0, 0.3],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 450),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF64748B).withValues(alpha: 0.08),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: _buildForm(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please sign in to access your dashboard',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 48),
        _buildLabel('Year'),
        const SizedBox(height: 8),
        _buildDropdownField(),
        const SizedBox(height: 24),
        _buildLabel('Username'),
        const SizedBox(height: 8),
        _buildInputField(
          controller: _usernameController,
          obscureText: false,
          icon: Icons.person_outline_rounded,
          hintText: 'Login ID',
        ),
        const SizedBox(height: 24),
        _buildLabel('Password'),
        const SizedBox(height: 8),
        _buildInputField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          icon: Icons.lock_outline_rounded,
          hintText: 'Password',
          toggleVisibility: _togglePasswordVisibility,
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading ? null : _showForgetPasswordDialog,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Forgot Password',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (_isHovered)
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
                  : const Text(
                'Login',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF334155),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.transparent),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedYear,
          isExpanded: true,
          icon: const Icon(Icons.unfold_more_rounded, color: Color(0xFF64748B), size: 24),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(16),
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          onChanged: (String? newValue) {
            if (newValue == customYearOptionKey) {
              _showCustomYearDialog();
            } else if (newValue != null) {
              setState(() {
                selectedYear = newValue;
              });
            }
          },
          items: yearOptions.map<DropdownMenuItem<String>>((String year) {
            bool isCustomItem = year == customYearOptionKey;
            return DropdownMenuItem<String>(
              value: year,
              child: Row(
                children: [
                  if (isCustomItem) ...[
                    const Icon(Icons.add_rounded, size: 18, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    year,
                    style: TextStyle(
                      color: isCustomItem ? const Color(0xFF2563EB) : const Color(0xFF0F172A),
                      fontWeight: isCustomItem ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required bool obscureText,
    required IconData icon,
    required String hintText,
    VoidCallback? toggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      enabled: !_isLoading,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w400),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 20, right: 12),
          child: Icon(icon, color: const Color(0xFF64748B), size: 22),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 50),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
        ),
        suffixIcon: toggleVisibility != null
            ? Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: const Color(0xFF64748B),
              size: 22,
            ),
            onPressed: toggleVisibility,
            splashRadius: 24,
          ),
        )
            : null,
      ),
    );
  }
}