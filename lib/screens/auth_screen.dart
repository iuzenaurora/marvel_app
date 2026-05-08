import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../theme/app_theme.dart';

// ════════════════════════════════════════════════════════════════════════════
// Auth State  –  Giữ nguyên logic quản lý trạng thái đăng nhập
// ════════════════════════════════════════════════════════════════════════════
class AuthState {
  static final AuthState _instance = AuthState._internal();
  factory AuthState() => _instance;
  AuthState._internal();

  bool isLoggedIn = false;
  String username = 'Nhà Khám Phá';
  String email = 'explorer@marveltravel.vn';

  void login(String inputEmail) {
    isLoggedIn = true;
    email = inputEmail.isEmpty ? 'explorer@marveltravel.vn' : inputEmail;
    username = inputEmail.split('@').first;
  }

  void logout() {
    isLoggedIn = false;
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Màn Hình Đăng Nhập  (LoginScreen)
// ════════════════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  final bool isDark;
  const LoginScreen({super.key, this.isDark = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 0 = Email, 1 = Số điện thoại
  int _tabIndex = 0;
  bool _obscurePassword = true;
  bool _isPhoneWithPassword = false;

  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _otpCtrl   = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final credential = _tabIndex == 0 ? _emailCtrl.text : _phoneCtrl.text;
    AuthState().login(credential);
    Navigator.pop(context, true);
  }

  Future<void> _handleGoogleLogin() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        AuthState().login(googleUser.email);
        // Cập nhật tên theo tài khoản Google nếu có
        if (googleUser.displayName != null && googleUser.displayName!.isNotEmpty) {
          AuthState().username = googleUser.displayName!;
        }
        if (mounted) Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đăng nhập Google thất bại: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Ảnh nền toàn màn hình ───────────────────────────────────────
          Image.asset(
            'assets/images/backgroundLogin4.jpg', // Dùng chung ảnh nền
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A4A28), Color(0xFF0A1E0F)],
                ),
              ),
            ),
          ),

          // ── Overlay tối giúp chữ dễ đọc hơn ──────────────────────────────
          Container(color: Colors.black.withOpacity(0.2)),

          // ── Nội dung ────────────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: _GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Toggle Tab: Email / Số điện thoại
                      _TabToggle(
                        labels: const ['Email', 'Số điện thoại'],
                        selected: _tabIndex,
                        onChanged: (i) => setState(() => _tabIndex = i),
                      ),
                      const SizedBox(height: 24),

                      // Input Forms
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _tabIndex == 0 ? _buildEmailTab() : _buildPhoneTab(),
                      ),

                      const SizedBox(height: 24),

                      // Google Login Button
                      _GoogleOutlineButton(
                        label: 'Đăng nhập bằng google',
                        onPressed: _handleGoogleLogin,
                      ),
                      const SizedBox(height: 16),

                      // Footer
                      _AuthFooter(
                        prefix: 'Chưa có tài khoản ? ',
                        action: 'Đăng ký ngay',
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RegisterScreen(isDark: widget.isDark),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailTab() {
    return Column(
      key: const ValueKey('email_tab'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthInput(
          hint: 'example@gmail.com',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          controller: _emailCtrl,
        ),
        const SizedBox(height: 16),
        _AuthInput(
          hint: '••••••••••••',
          icon: Icons.lock_outline_rounded,
          obscure: _obscurePassword,
          controller: _passCtrl,
          suffixIcon: _EyeButton(
            obscure: _obscurePassword,
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        const SizedBox(height: 20),
        _GreenButton(
          label: 'Đăng nhập',
          onPressed: _handleLogin,
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {},
          child: const Text(
            'Quên mật khẩu?',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneTab() {
    return Column(
      key: const ValueKey('phone_tab'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthInput(
          hint: 'Số điện thoại',
          icon: Icons.phone_android_rounded,
          keyboardType: TextInputType.phone,
          controller: _phoneCtrl,
        ),
        const SizedBox(height: 16),
      if (_isPhoneWithPassword)
        _AuthInput(
          hint: 'Mật khẩu',
          icon: Icons.lock_outline_rounded,
          obscure: _obscurePassword,
          controller: _passCtrl,
          suffixIcon: _EyeButton(
            obscure: _obscurePassword,
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        )
      else
        _AuthInput(
          hint: 'Mã OTP',
          icon: Icons.message_outlined,
          keyboardType: TextInputType.number,
          controller: _otpCtrl,
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {}, // Xử lý gửi mã OTP
                  child: const Text(
                    'Gửi mã',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      color: Color(0xFFE6A23C), // Màu cam vàng
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _GreenButton(
              label: _isPhoneWithPassword ? 'Đăng nhập' : 'Đăng nhập bằng OTP',
                onPressed: _handleLogin,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.6), width: 1),
              ),
              child: IconButton(
              icon: Icon(
                _isPhoneWithPassword ? Icons.message_outlined : Icons.lock_outline,
                color: Colors.white,
                size: 22,
              ),
              onPressed: () {
                setState(() {
                  _isPhoneWithPassword = !_isPhoneWithPassword;
                });
              },
              ),
            ),
          ],
        ),
      if (_isPhoneWithPassword) ...[
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {},
          child: const Text(
            'Quên mật khẩu?',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ],
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Màn Hình Đăng Ký  (RegisterScreen)
// ════════════════════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  final bool isDark;
  const RegisterScreen({super.key, this.isDark = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _isOtpStep      = false;

  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _registerOtpCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _registerOtpCtrl.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu xác nhận không khớp!')),
      );
      return;
    }
    if (_emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email hoặc số điện thoại!')),
      );
      return;
    }
    // Chuyển sang bước nhập mã OTP thay vì hoàn tất luôn
    setState(() {
      _isOtpStep = true;
    });
  }

  void _handleVerifyOtp() {
    if (_registerOtpCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mã xác nhận!')),
      );
      return;
    }
    // Hoàn tất Đăng ký
    AuthState().login(_emailCtrl.text.isNotEmpty
        ? _emailCtrl.text
        : 'newuser@marveltravel.vn');
    Navigator.pop(context, true);
  }

  Future<void> _handleGoogleLogin() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        AuthState().login(googleUser.email);
        // Cập nhật tên theo tài khoản Google nếu có
        if (googleUser.displayName != null && googleUser.displayName!.isNotEmpty) {
          AuthState().username = googleUser.displayName!;
        }
        if (mounted) Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đăng nhập Google thất bại: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/backgroundLogin4.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A4A28), Color(0xFF0A1E0F)],
                ),
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.2)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: _GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isOtpStep ? _buildOtpStep() : _buildFormStep(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormStep() {
    return Column(
      key: const ValueKey('form_step'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthInput(
          hint: 'Họ và tên',
          icon: Icons.person_outline_rounded,
          controller: _nameCtrl,
        ),
        const SizedBox(height: 16),
        _AuthInput(
          hint: 'Email hoặc số điện thoại',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          controller: _emailCtrl,
        ),
        const SizedBox(height: 16),
        _AuthInput(
          hint: 'Mật khẩu',
          icon: Icons.lock_outline_rounded,
          obscure: _obscurePass,
          controller: _passCtrl,
          suffixIcon: _EyeButton(
            obscure: _obscurePass,
            onTap: () => setState(() => _obscurePass = !_obscurePass),
          ),
        ),
        const SizedBox(height: 16),
        _AuthInput(
          hint: 'Xác nhận mật khẩu',
          icon: Icons.lock_outline_rounded,
          obscure: _obscureConfirm,
          controller: _confirmCtrl,
          suffixIcon: _EyeButton(
            obscure: _obscureConfirm,
            onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
        const SizedBox(height: 24),
        _GreenButton(
          label: 'Đăng ký',
          onPressed: _handleRegister,
        ),
        const SizedBox(height: 24),
        _GoogleOutlineButton(
          label: 'Đăng nhập bằng google',
          onPressed: () {},
        ),
        const SizedBox(height: 16),
        _AuthFooter(
          prefix: 'Đã có tài khoản ? ',
          action: 'Đăng nhập ngay',
          onTap: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LoginScreen(isDark: widget.isDark),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      key: const ValueKey('otp_step'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.mark_email_read_outlined, size: 64, color: Colors.white),
        const SizedBox(height: 16),
        const Text(
          'Xác thực tài khoản',
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Vui lòng nhập mã gồm 6 chữ số được gửi đến\n${_emailCtrl.text.isNotEmpty ? _emailCtrl.text : "email/số điện thoại của bạn"}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            color: Colors.white70,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        _AuthInput(
          hint: 'Mã xác nhận OTP',
          icon: Icons.security_rounded,
          keyboardType: TextInputType.number,
          controller: _registerOtpCtrl,
        ),
        const SizedBox(height: 24),
        _GreenButton(
          label: 'Xác nhận & Hoàn tất',
          onPressed: _handleVerifyOtp,
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => setState(() => _isOtpStep = false),
          child: const Text(
            'Quay lại chỉnh sửa thông tin',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              color: Colors.white70,
              fontSize: 14,
              decoration: TextDecoration.underline,
              decorationColor: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Các Widget Dùng Chung Nội Bộ (Private Widgets)
// ════════════════════════════════════════════════════════════════════════════

// ── Glassmorphism Card ────────────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.35), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Toggle Tab (Email / SĐT) ──────────────────────────────────────────────────
class _TabToggle extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  
  const _TabToggle({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final sel = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: sel ? Colors.white.withOpacity(0.35) : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Input Field ───────────────────────────────────────────────────────────────
class _AuthInput extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final TextEditingController? controller;

  const _AuthInput({
    super.key,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffixIcon,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          color: Colors.white,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(icon, color: Colors.white, size: 20),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

// ── Eye Button (hiện/ẩn mật khẩu) ────────────────────────────────────────────
class _EyeButton extends StatelessWidget {
  final bool obscure;
  final VoidCallback onTap;
  const _EyeButton({required this.obscure, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        // Icon theo hình có dạng vòng tròn dẹt hoặc con mắt, dùng icon cơ bản của Flutter
        obscure ? Icons.remove_red_eye_outlined : Icons.visibility_off_outlined,
        color: Colors.white70,
        size: 18,
      ),
      onPressed: onTap,
    );
  }
}

// ── Nút Xanh Lá Chính ────────────────────────────────────────────────────────
class _GreenButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _GreenButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00AE2C),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

// ── Nút Google ────────────────────────────────────────────────────────────────
class _GoogleOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _GoogleOutlineButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withOpacity(0.6), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GoogleLogo(),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Logo Google Vẽ Tay ────────────────────────────────────────────────────────
class _GoogleLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(20, 20), painter: _GoogleLogoPainter());
}

class _GoogleLogoPainter extends CustomPainter {
  static const _red    = Color(0xFFEA4335);
  static const _blue   = Color(0xFF4285F4);
  static const _yellow = Color(0xFFFBBC05);
  static const _green  = Color(0xFF34A853);

  static double _r(double deg) => deg * 3.14159265 / 180;

  @override
  void paint(Canvas canvas, Size s) {
    final c  = Offset(s.width / 2, s.height / 2);
    final r  = s.width / 2;
    final ir = r * 0.60;
    final sw = s.width * 0.22;

    canvas.drawCircle(c, r, Paint()..color = Colors.white);

    void arc(Color color, double start, double sweep) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ir),
        _r(start), _r(sweep), false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.butt,
      );
    }

    arc(_red,    205, 115);
    arc(_yellow,  90, 115);
    arc(_green,  145,  60);
    arc(_blue,   320, 115);

    canvas.drawLine(
      Offset(c.dx, c.dy),
      Offset(c.dx + ir, c.dy),
      Paint()
        ..color = _blue
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Footer Text (Chưa có tài khoản? Đăng ký ngay) ────────────────────────────
class _AuthFooter extends StatelessWidget {
  final String prefix;
  final String action;
  final VoidCallback onTap;
  
  const _AuthFooter({
    required this.prefix,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            color: Colors.white,
          ),
          children: [
            TextSpan(text: prefix),
            TextSpan(
              text: action,
              style: const TextStyle(
                color: Color(0xFFE6A23C), // Màu vàng/cam giống thiết kế
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}