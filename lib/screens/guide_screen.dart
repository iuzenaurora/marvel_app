import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Model dữ liệu mẫu ────────────────────────────────────────────────────────
class _GuideArticle {
  final String title;
  final String category;
  final String excerpt;
  final String imagePath;
  final String readTime;
  final IconData icon;

  const _GuideArticle({
    required this.title,
    required this.category,
    required this.excerpt,
    required this.imagePath,
    required this.readTime,
    required this.icon,
  });
}

const List<_GuideArticle> _kArticles = [
  _GuideArticle(
    title: 'Bí kíp xếp đồ cực gọn cho chuyến đi 5 ngày',
    category: 'Chuẩn bị',
    excerpt: 'Học cách cuộn quần áo và sử dụng túi zip để tối ưu không gian vali của bạn một cách triệt để nhất.',
    imagePath: 'assets/images/thumbnailHome2.jpg',
    readTime: '5 phút đọc',
    icon: Icons.card_travel_rounded,
  ),
  _GuideArticle(
    title: 'Top 10 món ăn đường phố phải thử ở Hội An',
    category: 'Ẩm thực',
    excerpt: 'Từ Cao Lầu, Mì Quảng đến Bánh mì Phượng, đây là danh sách bạn không thể bỏ qua khi đến phố cổ.',
    imagePath: 'assets/images/PhoCoHoiAn.jpg',
    readTime: '7 phút đọc',
    icon: Icons.restaurant_menu_rounded,
  ),
  _GuideArticle(
    title: 'Mẹo săn vé máy bay giá rẻ mùa du lịch',
    category: 'Mẹo vặt',
    excerpt: 'Thời điểm vàng để đặt vé và các công cụ giúp bạn theo dõi giá vé chính xác nhất.',
    imagePath: 'assets/images/VinhHaLong.jpg', // Dùng tạm ảnh có sẵn
    readTime: '4 phút đọc',
    icon: Icons.flight_takeoff_rounded,
  ),
  _GuideArticle(
    title: 'Cẩm nang trekking Lang Biang cho người mới',
    category: 'Trải nghiệm',
    excerpt: 'Chuẩn bị thể lực, dụng cụ cần thiết và những lưu ý an toàn khi chinh phục đỉnh núi này.',
    imagePath: 'assets/images/LangBiang.jpg',
    readTime: '10 phút đọc',
    icon: Icons.hiking_rounded,
  ),
];

// ── Giao diện chính ──────────────────────────────────────────────────────────
class GuideScreen extends StatefulWidget {
  final bool isDark;
  const GuideScreen({super.key, this.isDark = false});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _selectedCategory = 'Tất cả';
  final List<String> _categories = ['Tất cả', 'Chuẩn bị', 'Ẩm thực', 'Mẹo vặt', 'Trải nghiệm'];

  List<_GuideArticle> get _filteredArticles {
    if (_selectedCategory == 'Tất cả') return _kArticles;
    return _kArticles.where((a) => a.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final textColor = isDark ? Colors.white : AppColors.black;
    final bgColor = isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5);

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
              ),
            ),
            title: Text(
              'Cẩm nang du lịch',
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: textColor,
              ),
            ),
            centerTitle: false,
          ),

          // ── Header Banner ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Container(
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF32D445), Color(0xFF004311)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Icon(Icons.explore_rounded, size: 120, color: Colors.white.withOpacity(0.15)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Tips & Tricks',
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Trang bị kiến thức\ncho chuyến đi hoàn hảo',
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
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

          // ── Danh mục (Categories) ──
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? AppColors.primary 
                            : (isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 14,
                          color: isSelected 
                              ? Colors.white 
                              : (isDark ? Colors.white70 : AppColors.grey),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Danh sách bài viết ──
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: _filteredArticles.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'Chưa có bài viết nào trong mục này.',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            color: isDark ? Colors.white54 : AppColors.grey,
                          ),
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _ArticleCard(
                            article: _filteredArticles[index],
                            isDark: isDark,
                          ),
                        );
                      },
                      childCount: _filteredArticles.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Widget Thẻ Bài Viết ──────────────────────────────────────────────────────
class _ArticleCard extends StatelessWidget {
  final _GuideArticle article;
  final bool isDark;

  const _ArticleCard({required this.article, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.black;
    final subColor = isDark ? Colors.white60 : AppColors.grey;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Xử lý mở chi tiết bài viết ở đây
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh Thumbnail
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    article.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE8F5E9),
                      child: Icon(Icons.image_not_supported, size: 40, color: subColor),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(article.icon, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            article.category,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Nội dung text
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: textColor,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.excerpt,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 14,
                      color: subColor,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        article.readTime,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}