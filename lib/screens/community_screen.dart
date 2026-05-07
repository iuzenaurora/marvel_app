import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Model Dữ liệu mẫu ────────────────────────────────────────────────────────
class _CommunityPost {
  final String authorName;
  final String authorAvatar; // Trong thực tế dùng network image, ở đây dùng avatar mặc định
  final String timeAgo;
  final String title;
  final String contentSnippet;
  final String imagePath;
  final String category;
  final int likes;
  final int comments;

  const _CommunityPost({
    required this.authorName,
    required this.authorAvatar,
    required this.timeAgo,
    required this.title,
    required this.contentSnippet,
    required this.imagePath,
    required this.category,
    required this.likes,
    required this.comments,
  });
}

const List<_CommunityPost> _kPosts = [
  _CommunityPost(
    authorName: 'Minh Tuấn',
    authorAvatar: 'MT',
    timeAgo: '2 giờ trước',
    title: 'Review chi tiết chuyến đi Hạ Long 3N2Đ chỉ với 2tr500k',
    contentSnippet: 'Chào mọi người, vừa rồi nhóm mình 4 người vừa có chuyến đi Hạ Long cực kỳ ưng ý. Mình xin chia sẻ lại lịch trình và chi phí chi tiết cho bạn nào đang có ý định đi nhé...',
    imagePath: 'assets/images/VinhHaLong.jpg',
    category: 'Review',
    likes: 342,
    comments: 56,
  ),
  _CommunityPost(
    authorName: 'Hải Yến',
    authorAvatar: 'HY',
    timeAgo: '5 giờ trước',
    title: 'Góc sống ảo cực chill tại Phố Cổ Hội An',
    contentSnippet: 'Đến Hội An nhất định phải lượn lờ các quán cafe trên cao để ngắm toàn cảnh phố cổ rêu phong. Góc này chụp hoàng hôn thì bao đỉnh luôn ạ 🥰',
    imagePath: 'assets/images/PhoCoHoiAn.jpg',
    category: 'Check-in',
    likes: 890,
    comments: 124,
  ),
  _CommunityPost(
    authorName: 'Hoàng Phong',
    authorAvatar: 'HP',
    timeAgo: '1 ngày trước',
    title: 'Kinh nghiệm trekking Lang Biang cho người mới',
    contentSnippet: 'Cung đường đi không quá khó nhưng đòi hỏi thể lực ổn định. Các bạn nhớ chuẩn bị giày có độ bám tốt và mang đủ nước nhé. Dưới đây là list đồ cần chuẩn bị...',
    imagePath: 'assets/images/LangBiang.jpg',
    category: 'Kinh nghiệm',
    likes: 215,
    comments: 42,
  ),
];

// ── Giao diện chính ──────────────────────────────────────────────────────────
class CommunityScreen extends StatefulWidget {
  final bool isDark;
  const CommunityScreen({super.key, this.isDark = false});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String _selectedCategory = 'Mới nhất';
  final List<String> _categories = ['Mới nhất', 'Review', 'Kinh nghiệm', 'Check-in', 'Lịch trình'];

  List<_CommunityPost> get _filteredPosts {
    if (_selectedCategory == 'Mới nhất') return _kPosts;
    return _kPosts.where((p) => p.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final textColor = isDark ? Colors.white : AppColors.black;
    final bgColor = isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5);

    return Scaffold(
      backgroundColor: bgColor,
      // Nút Viết bài mới
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Xử lý mở form viết bài
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.edit_document, color: Colors.white),
        label: const Text('Viết bài', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──
          SliverAppBar(
            backgroundColor: bgColor,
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
              'Cộng đồng',
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: textColor,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.search_rounded, color: textColor),
                onPressed: () {},
              ),
            ],
          ),

          // ── Thanh Phân loại (Categories) ──
          SliverToBoxAdapter(
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                        color: isSelected ? AppColors.primary : (isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 14,
                          color: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.grey),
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
            sliver: _filteredPosts.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.article_outlined, size: 64, color: isDark ? Colors.white24 : AppColors.grey.withOpacity(0.5)),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có bài viết nào',
                              style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: isDark ? Colors.white54 : AppColors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: _CommunityPostCard(
                            post: _filteredPosts[index],
                            isDark: isDark,
                          ),
                        );
                      },
                      childCount: _filteredPosts.length,
                    ),
                  ),
          ),
          
          const SliverToBoxAdapter(child: SizedBox(height: 80)), // Lùi lại 1 chút để không bị che bởi FAB
        ],
      ),
    );
  }
}

// ── Widget Thẻ Bài Viết ──────────────────────────────────────────────────────
class _CommunityPostCard extends StatelessWidget {
  final _CommunityPost post;
  final bool isDark;

  const _CommunityPostCard({required this.post, required this.isDark});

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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Xem chi tiết bài viết
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Avatar + Tên + Thời gian
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: Text(
                        post.authorAvatar,
                        style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 15, color: textColor),
                          ),
                          Row(
                            children: [
                              Text(post.timeAgo, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 12, color: subColor)),
                              const SizedBox(width: 8),
                              Icon(Icons.public, size: 12, color: subColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.more_horiz, color: subColor),
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Nội dung Text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w800, fontSize: 18, color: textColor, height: 1.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      post.contentSnippet,
                      style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: isDark ? Colors.white70 : Colors.black87, height: 1.4),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Hình ảnh đính kèm
              if (post.imagePath.isNotEmpty)
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Image.asset(
                    post.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),

              // Tương tác (Like, Comment, Share)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    _InteractionButton(
                      icon: Icons.thumb_up_alt_outlined,
                      label: post.likes.toString(),
                      color: subColor,
                    ),
                    const SizedBox(width: 24),
                    _InteractionButton(
                      icon: Icons.mode_comment_outlined,
                      label: post.comments.toString(),
                      color: subColor,
                    ),
                    const Spacer(),
                    _InteractionButton(
                      icon: Icons.share_outlined,
                      label: 'Chia sẻ',
                      color: subColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InteractionButton({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, fontWeight: FontWeight.w500, color: color),
        ),
      ],
    );
  }
}