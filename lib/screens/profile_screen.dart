import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'about_us_screen.dart';
import 'my_itineraries_screen.dart';
class ProfileScreen extends StatefulWidget {
  final VoidCallback? onAuthChanged;
  final bool isDark;
  const ProfileScreen({super.key, this.onAuthChanged, this.isDark = false});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthState();

  @override
  Widget build(BuildContext context) {
    if (!_auth.isLoggedIn) return _GuestProfile(onLogin: _onLogin, isDark: widget.isDark);
    return _LoggedProfile(username: _auth.username, email: _auth.email, onLogout: _onLogout, isDark: widget.isDark);
  }

  Future<void> _onLogin() async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (ok == true) { setState(() {}); widget.onAuthChanged?.call(); }
  }

  void _onLogout() {
    AuthState().logout();
    setState(() {});
    widget.onAuthChanged?.call();
  }
}

class _GuestProfile extends StatelessWidget {
  final VoidCallback onLogin;
  final bool isDark;
  const _GuestProfile({required this.onLogin, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar placeholder
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF32D445), Color(0xFF004311)]),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: const Icon(Icons.person, size: 52, color: Colors.white),
                ),
                const SizedBox(height: 24),
                Text('Chưa đăng nhập', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 24, color: isDark ? Colors.white : Colors.black)),
                const SizedBox(height: 8),
                Text('Đăng nhập để trải nghiệm đầy đủ các tính năng của Marvel Travel', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: isDark ? Colors.white70 : AppColors.grey), textAlign: TextAlign.center),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: onLogin,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: const Text('Đăng nhập', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity, height: 54,
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: const Text('Tạo tài khoản mới', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 40),
                // Feature preview
                Text('Tính năng khi đăng nhập', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: isDark ? Colors.white : Colors.black)),
                const SizedBox(height: 16),
                ...[
                  ['Lưu địa điểm yêu thích', Icons.bookmark_outlined],
                  ['Bình luận & đánh giá', Icons.comment_outlined],
                  ['Lập lịch trình cá nhân', Icons.calendar_month_outlined],
                  ['Cộng đồng du lịch', Icons.group_outlined],
                ].map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Icon(f[1] as IconData, color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Text(f[0] as String, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: isDark ? Colors.white : Colors.black)),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoggedProfile extends StatelessWidget {
  final String username;
  final String email;
  final VoidCallback onLogout;
  final bool isDark;
  const _LoggedProfile({required this.username, required this.email, required this.onLogout, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF004311), Color(0xFF00AE2C)]),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
                  child: Column(
                    children: [
                      // Avatar
                      Stack(
                        children: [
                          Container(
                            width: 90, height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(Icons.person, size: 52, color: Colors.white),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              width: 28, height: 28,
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                              child: const Icon(Icons.camera_alt, size: 16, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(username, style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 22, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(email, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: Colors.white.withOpacity(0.8))),
                      const SizedBox(height: 20),
                      // Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _Stat(value: '12', label: 'Địa điểm'),
                          Container(width: 1, height: 36, color: Colors.white30),
                          _Stat(value: '5', label: 'Lịch trình'),
                          Container(width: 1, height: 36, color: Colors.white30),
                          _Stat(value: '28', label: 'Bài viết'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Menu sections
            _Section(title: 'Tài khoản', isDark: isDark, items: [
              _MenuItem(icon: Icons.person_outline, label: 'Thông tin cá nhân', isDark: isDark, onTap: () {}),
              _MenuItem(icon: Icons.notifications_outlined, label: 'Thông báo', isDark: isDark, onTap: () {}),
              _MenuItem(icon: Icons.lock_outline, label: 'Bảo mật', isDark: isDark, onTap: () {}),
            ]),
            const SizedBox(height: 12),
            _Section(title: 'Hoạt động', isDark: isDark, items: [
              _MenuItem(icon: Icons.bookmark_outline, label: 'Địa điểm yêu thích', isDark: isDark, onTap: () {}),
              _MenuItem(icon: Icons.rate_review_outlined, label: 'Đánh giá của tôi', isDark: isDark, onTap: () {}),
              _MenuItem(
  icon: Icons.calendar_month_outlined, 
  label: 'Lịch trình của tôi', 
  isDark: isDark, 
  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyItinerariesScreen(isDark: isDark))),
),
            ]),
            const SizedBox(height: 12),
            _Section(title: 'Khác', isDark: isDark, items: [
              _MenuItem(
    icon: Icons.info_outline, 
    label: 'Về chúng tôi', 
    isDark: isDark, 
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen(isDark: isDark)))
  ),
              _MenuItem(icon: Icons.help_outline, label: 'Trợ giúp', isDark: isDark, onTap: () {}),
              _MenuItem(icon: Icons.settings_outlined, label: 'Cài đặt', isDark: isDark, onTap: () {}),
            ]),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity, height: 52,
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Đăng xuất', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: Colors.red)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w900, fontSize: 22, color: Colors.white)),
      Text(label, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 12, color: Colors.white.withOpacity(0.8))),
    ],
  );
}

class _Section extends StatelessWidget {
  final String title;
  final bool isDark;
  final List<_MenuItem> items;
  const _Section({required this.title, this.isDark = false, required this.items});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 13, color: isDark ? Colors.white70 : AppColors.grey, letterSpacing: 0.5)),
        ),
        Container(
          decoration: BoxDecoration(color: isDark ? const Color(0xFF0F172A) : Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.04), blurRadius: 8)]),
          child: Column(
            children: List.generate(items.length, (i) => Column(
              children: [
                items[i],
                if (i < items.length - 1) Divider(height: 1, indent: 56, color: isDark ? Colors.white10 : Colors.grey[300]),
              ],
            )),
          ),
        ),
      ],
    ),
  );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, this.isDark = false, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: AppColors.primary, size: 20),
    ),
    title: Text(label, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 15, color: isDark ? Colors.white : Colors.black)),
    trailing: Icon(Icons.chevron_right, color: isDark ? Colors.white30 : AppColors.grey, size: 18),
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
  );
}
