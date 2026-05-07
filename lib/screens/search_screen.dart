import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _Post {
  final String title;
  final String location;
  final String author;
  final double rating;
  final int views;
  final String type; // 'article' | 'video' | 'image'
  final Color color;
  const _Post({required this.title, required this.location, required this.author, this.rating = 4.5, this.views = 1200, required this.type, required this.color});
}

const _kPosts = [
  _Post(title: 'Khám phá Vịnh Hạ Long mùa hè', location: 'Quảng Ninh', author: 'Minh Tuấn', rating: 4.9, views: 3421, type: 'article', color: Color(0xFF00AE2C)),
  _Post(title: 'Video du lịch Đà Nẵng 4K', location: 'Đà Nẵng', author: 'Travel VN', rating: 4.8, views: 12000, type: 'video', color: Color(0xFF1F04B3)),
  _Post(title: 'Ảnh đẹp Hội An về đêm', location: 'Hội An', author: 'Photo Club', rating: 4.7, views: 5600, type: 'image', color: Color(0xFFFF9800)),
  _Post(title: 'Sapa mùa lúa chín tháng 9', location: 'Lào Cai', author: 'Phong Sơn', rating: 4.9, views: 8900, type: 'article', color: Color(0xFF9C27B0)),
  _Post(title: 'Review Phú Quốc 5 ngày 4 đêm', location: 'Kiên Giang', author: 'Linh Travel', rating: 4.6, views: 6700, type: 'video', color: Color(0xFF00BCD4)),
  _Post(title: 'Bình minh trên đỉnh Fansipan', location: 'Lào Cai', author: 'Hiker VN', rating: 5.0, views: 9200, type: 'image', color: Color(0xFFE91E63)),
  _Post(title: 'Cung đường Hà Giang mùa hoa tam giác mạch', location: 'Hà Giang', author: 'Moto Tour', rating: 4.8, views: 11000, type: 'article', color: Color(0xFF795548)),
  _Post(title: 'Nha Trang – thành phố biển', location: 'Khánh Hòa', author: 'Beach Life', rating: 4.5, views: 4300, type: 'image', color: Color(0xFF2196F3)),
];

class SearchScreen extends StatefulWidget {
  final bool isDark;
  const SearchScreen({super.key, this.isDark = false});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _searchCtrl = TextEditingController();
  String _query = '';
  final List<String> _trending = ['Hạ Long', 'Đà Lạt', 'Hội An', 'Sapa', 'Phú Quốc', 'Nha Trang'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text));
  }

  @override
  void dispose() {
    _tab.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_Post> get _filtered => _kPosts.where((p) =>
      _query.isEmpty ||
      p.title.toLowerCase().contains(_query.toLowerCase()) ||
      p.location.toLowerCase().contains(_query.toLowerCase())).toList();

  List<_Post> _byType(String type) => _filtered.where((p) => p.type == type).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5),
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverToBoxAdapter(
            child: Container(
              color: widget.isDark ? const Color(0xFF0F172A) : Colors.white,
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Khám phá', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w900, fontSize: 28, color: widget.isDark ? Colors.white : Colors.black)),
                          Text('Bài viết · Video · Hình ảnh', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: widget.isDark ? Colors.white70 : AppColors.grey)),
                          const SizedBox(height: 16),
                          // Search bar
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: _searchCtrl,
                              style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 15, color: widget.isDark ? Colors.white : Colors.black),
                              decoration: InputDecoration(
                                hintText: 'Tìm kiếm địa điểm, bài viết...',
                                hintStyle: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: widget.isDark ? Colors.white60 : AppColors.grey),
                                prefixIcon: Icon(Icons.search, color: AppColors.primary, size: 22),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); })
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Trending
                    if (_query.isEmpty) Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('🔥 Xu hướng', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.grey)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8, runSpacing: 8,
                            children: _trending.map((t) => GestureDetector(
                              onTap: () { _searchCtrl.text = t; setState(() => _query = t); },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                                ),
                                child: Text(t, style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500)),
                              ),
                            )).toList(),
                          ),
                        ],
                      ),
                    ),
                    // Tabs
                    TabBar(
                      controller: _tab,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.grey,
                      indicatorColor: AppColors.primary,
                      labelStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w600, fontSize: 14),
                      tabs: const [
                        Tab(text: 'Tất cả'),
                        Tab(text: 'Bài viết'),
                        Tab(text: 'Video'),
                        Tab(text: 'Hình ảnh'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tab,
          children: [
            _PostList(posts: _filtered, isDark: widget.isDark),
            _PostList(posts: _byType('article'), isDark: widget.isDark),
            _PostList(posts: _byType('video'), isDark: widget.isDark),
            _PostList(posts: _byType('image'), isDark: widget.isDark),
          ],
        ),
      ),
    );
  }
}

class _PostList extends StatelessWidget {
  final List<_Post> posts;
  final bool isDark;
  const _PostList({required this.posts, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: AppColors.grey),
          SizedBox(height: 12),
          Text('Không tìm thấy kết quả', style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: AppColors.grey, fontSize: 16)),
        ],
      ));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _PostCard(post: posts[i], isDark: isDark),
    );
  }
}

class _PostCard extends StatelessWidget {
  final _Post post;
  final bool isDark;
  const _PostCard({required this.post, this.isDark = false});

  IconData get _typeIcon {
    switch (post.type) {
      case 'video': return Icons.play_circle_outline;
      case 'image': return Icons.photo_outlined;
      default: return Icons.article_outlined;
    }
  }

  String get _typeLabel {
    switch (post.type) {
      case 'video': return 'Video';
      case 'image': return 'Hình ảnh';
      default: return 'Bài viết';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          // Thumbnail
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
              color: post.color.withOpacity(0.15),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(_typeIcon, color: post.color, size: 36),
                if (post.type == 'video')
                  Positioned(
                    bottom: 6, right: 6,
                    child: Container(
                      width: 20, height: 20,
                      decoration: BoxDecoration(color: post.color, shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow, color: Colors.white, size: 12),
                    ),
                  ),
              ],
            ),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: post.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                        child: Text(_typeLabel, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 10, color: post.color, fontWeight: FontWeight.w600)),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Color(0xFFFFD700), size: 14),
                      const SizedBox(width: 2),
                      Text(post.rating.toString(), style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(post.title, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 14, color: isDark ? Colors.white : Colors.black), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 12, color: isDark ? Colors.white60 : AppColors.grey),
                      const SizedBox(width: 2),
                      Expanded(child: Text(post.location, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 11, color: isDark ? Colors.white70 : AppColors.grey))),
                      Icon(Icons.remove_red_eye_outlined, size: 12, color: isDark ? Colors.white60 : AppColors.grey),
                      const SizedBox(width: 2),
                      Text('${post.views}', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 11, color: isDark ? Colors.white70 : AppColors.grey)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Tác giả: ${post.author}', style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 11, color: AppColors.primary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
