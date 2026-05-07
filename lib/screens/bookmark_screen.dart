import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class _Bookmark {
  final String name;
  final String province;
  final double rating;
  final String category;
  final Color color;
  final IconData icon;
  const _Bookmark({required this.name, required this.province, this.rating = 4.5, required this.category, required this.color, required this.icon});
}

const _kBookmarks = [
  _Bookmark(name: 'Vịnh Hạ Long', province: 'Quảng Ninh', rating: 4.9, category: 'Biển đảo', color: Color(0xFF00AE2C), icon: Icons.water),
  _Bookmark(name: 'Phố Cổ Hội An', province: 'Quảng Nam', rating: 4.8, category: 'Di sản', color: Color(0xFFFF9800), icon: Icons.villa),
  _Bookmark(name: 'Sapa', province: 'Lào Cai', rating: 4.7, category: 'Núi rừng', color: Color(0xFF9C27B0), icon: Icons.ac_unit),
];

class BookmarkScreen extends StatefulWidget {
  final bool isDark;
  const BookmarkScreen({super.key, this.isDark = false});
  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  final List<_Bookmark> _saved = List.from(_kBookmarks);

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = AuthState().isLoggedIn;
    return Scaffold(
      backgroundColor: widget.isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Yêu thích', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w900, fontSize: 28, color: widget.isDark ? Colors.white : Colors.black)),
                      Text('${_saved.length} địa điểm đã lưu', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: widget.isDark ? Colors.white70 : AppColors.grey)),
                    ],
                  ),
                  const Spacer(),
                  if (isLoggedIn)
                    IconButton(
                      icon: const Icon(Icons.sort, color: AppColors.primary),
                      onPressed: () {},
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!isLoggedIn)
              Expanded(child: _GuestView(isDark: widget.isDark))
            else if (_saved.isEmpty)
              Expanded(child: Center(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: widget.isDark ? Colors.white60 : AppColors.grey),
                  const SizedBox(height: 16),
                  Text('Chưa có địa điểm yêu thích', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 16, color: widget.isDark ? Colors.white : AppColors.grey)),
                  const SizedBox(height: 8),
                  Text('Hãy khám phá và lưu lại những nơi bạn muốn đến!', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 13, color: widget.isDark ? Colors.white70 : AppColors.grey), textAlign: TextAlign.center),
                ],
              )))
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _saved.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _BookmarkCard(
                    bookmark: _saved[i],
                    isDark: widget.isDark,
                    onRemove: () => setState(() => _saved.removeAt(i)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GuestView extends StatelessWidget {
  final bool isDark;
  const _GuestView({this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.bookmark_border, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text('Đăng nhập để lưu địa điểm', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 20, color: isDark ? Colors.white : Colors.black), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Lưu lại những địa điểm bạn yêu thích để xem lại bất cứ lúc nào.', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: isDark ? Colors.white70 : AppColors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Đăng nhập', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Tạo tài khoản mới', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  final _Bookmark bookmark;
  final bool isDark;
  final VoidCallback onRemove;
  const _BookmarkCard({required this.bookmark, this.isDark = false, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(color: bookmark.color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(bookmark.icon, color: bookmark.color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(bookmark.name, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: isDark ? Colors.white : Colors.black)),
                  Text(bookmark.province, style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 13, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: bookmark.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Text(bookmark.category, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 11, color: bookmark.color, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: Color(0xFFFFD700), size: 13),
                      const SizedBox(width: 2),
                      Text(bookmark.rating.toString(), style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.bookmark, color: AppColors.primary, size: 22),
                  onPressed: onRemove,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
