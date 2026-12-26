import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/colors.dart';
import '../routes/app_routes.dart';
import '../services/api_config.dart';
import '../services/app_session.dart';
import '../services/firebase_auth_service.dart';
import '../services/instructor_api_service.dart';
import '../widgets/account_chooser_dialog.dart';
import '../widgets/app_alert_dialog.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/nexa_logo.dart';
import '../widgets/social_button.dart';
import 'auth/login_loading_screen.dart';

class AuthScreen extends StatefulWidget {
  final bool initialIsSignUp;

  const AuthScreen({
    super.key,
    this.initialIsSignUp = true,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late bool _isSignUp;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nikController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Foto KTP yang dipilih dari galeri
  Uint8List? _ktpBytes;
  String? _ktpName;

  // Entrance Animations
  late AnimationController _entranceController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  late Animation<double> _cardFadeAnimation;
  late Animation<Offset> _cardSlideAnimation;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialIsSignUp;

    // Kolom No HP dan NIK hanya boleh angka, dibatasi panjangnya
    _phoneController.addListener(() => _limitDigits(_phoneController, 13));
    _nikController.addListener(() => _limitDigits(_nikController, 16));

    // Staggered Entrance Animation Setup
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _headerFadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _cardFadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
    );

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nikController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Buang karakter selain angka dan potong sesuai batas panjang.
  void _limitDigits(TextEditingController controller, int maxLength) {
    final text = controller.text;
    var clean = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length > maxLength) {
      clean = clean.substring(0, maxLength);
    }
    if (clean != text) {
      controller.value = TextEditingValue(
        text: clean,
        selection: TextSelection.collapsed(offset: clean.length),
      );
    }
  }

  // Buka galeri untuk memilih foto KTP
  Future<void> _pickKtp() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _ktpBytes = bytes;
        _ktpName = picked.name;
      });
    } catch (_) {
      if (!mounted) return;
      showFillWarningDialog(context,
          text: 'Foto KTP gagal dipilih,\nsilakan coba lagi.');
    }
  }

  // Kotak "Foto KTP" (sesuai desain baru dengan garis putus-putus maroon)
  Widget _buildKtpUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto KTP',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: Color(0xFF1F1F1F),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        CustomPaint(
          painter: const _DashedRRectPainter(
            color: AppColors.primaryMaroon,
            strokeWidth: 1.6,
            radius: 12,
          ),
          child: Material(
            color: const Color(0xFFFBEFEF),
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _pickKtp,
              child: _ktpBytes == null
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 26,
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Unggah KTP',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.primaryMaroon,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'JPG atau PNG, tulisan harus terbaca',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.primaryMaroon,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.memory(
                            _ktpBytes!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Container(
                          color: AppColors.primaryMaroon,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _ktpName ?? 'KTP dipilih',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const Text(
                                'Ganti foto',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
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
        const SizedBox(height: 6),
        const Text(
          'Dipakai untuk verifikasi identitas instruktur.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11.5,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  // Daftar -> Konfirmasi Akun -> Buat Profil -> ... (akun baru KOSONG)
  // Masuk  -> Loading -> Home (isi mengikuti akun yang masuk)
  bool _submittingAuth = false;

  Future<void> _submit() async {
    if (_submittingAuth) return;
    final session = AppSession.instance;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final phone = _phoneController.text.trim();
    final nik = _nikController.text.trim();

    final kosong = email.isEmpty ||
        password.isEmpty ||
        (_isSignUp &&
            (_confirmPasswordController.text.isEmpty ||
                phone.isEmpty ||
                nik.isEmpty ||
                _ktpBytes == null));
    if (kosong) {
      showLoginFailedDialog(context); // "Gagal Ke Akun!"
      return;
    }

    if (_isSignUp) {
      if (!phone.startsWith('08') || phone.length < 10) {
        showFillWarningDialog(context,
            text: 'Nomor HP harus diawali 08\ndan minimal 10 digit.');
        return;
      }
      if (nik.length != 16) {
        showFillWarningDialog(context, text: 'NIK harus 16 digit.');
        return;
      }
      if (password != _confirmPasswordController.text) {
        showFillWarningDialog(context, text: 'Kata sandi tidak sama!');
        return;
      }

      setState(() => _submittingAuth = true);
      final res = await FirebaseAuthService.registerWithEmail(
        email: email,
        password: password,
      );
      if (!mounted) return;
      setState(() => _submittingAuth = false);

      if (!res.success) {
        showFillWarningDialog(context, text: res.message);
        return;
      }

      session.register(email, password);
      await InstructorApiService.updateProfile(
        name: ApiConfig.userName,
        phone: phone,
      );
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.accountConfirmed);
    } else {
      setState(() => _submittingAuth = true);
      final res = await FirebaseAuthService.loginWithEmail(
        email: email,
        password: password,
      );
      if (!mounted) return;

      if (!res.success) {
        setState(() => _submittingAuth = false);
        showFillWarningDialog(context, text: res.message);
        return;
      }

      await InstructorApiService.syncInstructorSession();
      if (!mounted) return;
      setState(() => _submittingAuth = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginLoadingScreen(method: LoginMethod.email),
        ),
      );
    }
  }

  Future<void> _socialLogin(SocialProvider provider) async {
    if (_submittingAuth) return;
    final isGoogle = provider == SocialProvider.google;
    if (isGoogle) {
      setState(() => _submittingAuth = true);
      final res = await FirebaseAuthService.signInWithGoogle();
      if (!mounted) return;

      if (!res.success) {
        setState(() => _submittingAuth = false);
        showFillWarningDialog(context, text: res.message);
        return;
      }

      await InstructorApiService.syncInstructorSession();
      if (!mounted) return;
      setState(() => _submittingAuth = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginLoadingScreen(method: LoginMethod.google),
        ),
      );
      return;
    }

    final label = AppSession.demoFacebookName;
    final ok = await showAccountChooser(
      context,
      provider: provider,
      accountLabel: label,
    );
    if (!ok || !mounted) return;
    if (AppSession.instance.signInWithSocial(provider, label) == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginLoadingScreen(
          method: LoginMethod.facebook,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isDesktop = screenWidth > 600;

    // Build the core mobile auth layout
    Widget authContent = Column(
      children: [
        // Top Header Section (Logo + Heading) with Slide-Down Entrance
        SlideTransition(
          position: _headerSlideAnimation,
          child: FadeTransition(
            opacity: _headerFadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 20.0,
                horizontal: 24.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  NexaLogo(
                    tileSize: 42.0,
                    borderWidth: 2.0,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Next level starts here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom White Card with Slide-Up Entrance
        Expanded(
          child: SlideTransition(
            position: _cardSlideAnimation,
            child: FadeTransition(
              opacity: _cardFadeAnimation,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28.0,
                      vertical: 24.0,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Form Title with smooth text transition
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _isSignUp
                                  ? 'Buat akun instruktur'
                                  : 'Masuk ke akun Anda',
                              key: ValueKey<bool>(_isSignUp),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // E-mail field
                          CustomTextField(
                            label: 'E-mail',
                            hintText: 'nama@email.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),

                          // No. HP, NIK, Foto KTP (hanya saat Daftar)
                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: _isSignUp
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SizedBox(height: 16),
                                      CustomTextField(
                                        label: 'No. HP',
                                        hintText: '08xxxxxxxxxx',
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                      ),
                                      const SizedBox(height: 16),
                                      CustomTextField(
                                        label: 'NIK',
                                        hintText: '16 digit sesuai KTP',
                                        controller: _nikController,
                                        keyboardType: TextInputType.number,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildKtpUpload(),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 16),

                          // Password field
                          CustomTextField(
                            label: 'Password',
                            hintText:
                                _isSignUp ? 'Buat password' : 'Masukkan password',
                            controller: _passwordController,
                            isPassword: true,
                          ),

                          // Konfirmasi password (hanya saat Daftar)
                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: _isSignUp
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SizedBox(height: 16),
                                      CustomTextField(
                                        label: 'Konfirmasi password',
                                        hintText: 'Ulangi password',
                                        controller: _confirmPasswordController,
                                        isPassword: true,
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),

                          const SizedBox(height: 24),

                          // Primary Action Button ("Daftar" / "Masuk")
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _submittingAuth ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryMaroon,
                                disabledBackgroundColor:
                                    AppColors.primaryMaroon.withValues(alpha: 0.65),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _submittingAuth
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 250),
                                      child: Text(
                                        _isSignUp ? 'Daftar' : 'Masuk',
                                        key: ValueKey<bool>(_isSignUp),
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // "atau daftar dengan" / "atau masuk dengan"
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                              _isSignUp
                                  ? 'atau daftar dengan'
                                  : 'atau masuk dengan',
                              key: ValueKey<bool>(_isSignUp),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12.5,
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Social Icons (menggunakan ikon & posisi yang sudah ada)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SocialIconButton(
                                type: SocialType.google,
                                onTap: () => _socialLogin(SocialProvider.google),
                              ),
                              const SizedBox(width: 18),
                              SocialIconButton(
                                type: SocialType.facebook,
                                onTap: () =>
                                    _socialLogin(SocialProvider.facebook),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Toggle Sign Up / Login Footer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isSignUp
                                    ? 'Sudah punya akun? '
                                    : 'Belum punya akun? ',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: Color(0xFF1F1F1F),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isSignUp = !_isSignUp;
                                  });
                                },
                                child: Text(
                                  _isSignUp ? 'Masuk' : 'Daftar',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryMaroon,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primaryMaroon,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Safe Area bottom padding
                          SizedBox(
                            height: mediaQuery.padding.bottom + 12,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.primaryMaroon,
      body: SafeArea(
        bottom: false,
        child: isDesktop
            // Responsive Desktop/Tablet container: centered with sleek max-width
            ? Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 440),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMaroon,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 32,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: authContent,
                ),
              )
            // Mobile full screen
            : authContent,
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 5.0;
    const dashSpace = 4.5;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.radius != radius;
}
