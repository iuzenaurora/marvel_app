import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../theme/app_theme.dart';

// ── Quản lý Trạng thái Đăng nhập ──
class AuthState {
  static final AuthState _instance = AuthState._internal();
  factory AuthState() => _instance;
  AuthState._internal();

  bool isLoggedIn = false;
  String username = '';
  String email = '';

  void login(String name, String mail) {
    isLoggedIn = true;
    username = name;
    email = mail;
  }

  void logout() {
    isLoggedIn = false;
    username = '';
    email = '';
  }
}

// ── Màn hình Đăng nhập ──
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoginWithPhone = false;
  bool _obscurePassword = true;
  
  final _identifierController = TextEditingController();
  final _passwordOrOtpController = TextEditingController();
  
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  void _handleLogin() {
    if (_identifierController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập thông tin đăng nhập!'), backgroundColor: Colors.red),
      );
      return;
    }
    
    // Giả lập Đăng nhập thành công
    String username = _isLoginWithPhone ? 'Người dùng Số ĐT' : 'Người dùng Email';
    String emailOrPhone = _identifierController.text.trim();
    
    AuthState().login(username, emailOrPhone);
    Navigator.pop(context, true);
  }

  Future<void> _handleGoogleLogin() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đang kết nối Google...'), backgroundColor: AppColors.primary),
      );

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // Người dùng đã hủy đăng nhập (đóng hộp thoại)
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        return;
      }

      // Đăng nhập thành công, lấy tên và email thực tế
      AuthState().login(googleUser.displayName ?? 'Google User', googleUser.email);
      if (mounted) Navigator.pop(context, true);
      
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi đăng nhập Google: $error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chào mừng trở lại! 👋',
              style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 28, fontWeight: FontWeight.w800, color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(
              'Đăng nhập để tiếp tục khám phá Việt Nam',
              style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),

            // Tabs: Email / Số điện thoại
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isLoginWithPhone = false;
                        _identifierController.clear();
                        _passwordOrOtpController.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isLoginWithPhone ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: !_isLoginWithPhone ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
                        ),
                        alignment: Alignment.center,
                        child: Text('Email', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: !_isLoginWithPhone ? FontWeight.w700 : FontWeight.w500, color: !_isLoginWithPhone ? AppColors.primary : Colors.grey[600])),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isLoginWithPhone = true;
                        _identifierController.clear();
                        _passwordOrOtpController.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isLoginWithPhone ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: _isLoginWithPhone ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
                        ),
                        alignment: Alignment.center,
                        child: Text('Số điện thoại', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: _isLoginWithPhone ? FontWeight.w700 : FontWeight.w500, color: _isLoginWithPhone ? AppColors.primary : Colors.grey[600])),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Nhập Liệu
            TextField(
              controller: _identifierController,
              keyboardType: _isLoginWithPhone ? TextInputType.phone : TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: _isLoginWithPhone ? 'Số điện thoại' : 'Email',
                prefixIcon: Icon(_isLoginWithPhone ? Icons.phone_android_rounded : Icons.email_outlined, color: AppColors.primary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordOrOtpController,
              obscureText: !_isLoginWithPhone ? _obscurePassword : false,
              keyboardType: _isLoginWithPhone ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                labelText: _isLoginWithPhone ? 'Mã OTP' : 'Mật khẩu',
                prefixIcon: Icon(_isLoginWithPhone ? Icons.message_rounded : Icons.lock_outline_rounded, color: AppColors.primary),
                suffixIcon: !_isLoginWithPhone ? IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ) : TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi mã OTP!')));
                  },
                  child: const Text('Gửi mã', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
              ),
            ),
            
            if (!_isLoginWithPhone)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Quên mật khẩu?', style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              )
            else const SizedBox(height: 12),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: const Text('Đăng nhập', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 32),

            // Hoặc đăng nhập bằng
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey[300])),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Hoặc đăng nhập bằng', style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: Colors.grey[500], fontSize: 14)),
                ),
                Expanded(child: Divider(color: Colors.grey[300])),
              ],
            ),
            const SizedBox(height: 24),

            // Nút Đăng nhập Google
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: _handleGoogleLogin,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.g_mobiledata_rounded, size: 36, color: Colors.redAccent),
                label: const Text('Đăng nhập bằng Google', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
              ),
            ),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Chưa có tài khoản?', style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: Colors.grey[600])),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                  },
                  child: const Text('Đăng ký ngay', style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Màn hình Đăng ký ──
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tạo tài khoản mới 🚀',
              style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 28, fontWeight: FontWeight.w800, color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(
              'Cùng tham gia cộng đồng Marvel Travel',
              style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            
            TextField(
              decoration: InputDecoration(
                labelText: 'Họ và tên',
                prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Email hoặc Số điện thoại',
                prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Mật khẩu',
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đăng ký thành công!')));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Đăng ký', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}