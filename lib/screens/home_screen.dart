import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'community_screen.dart'; // Đã thêm màn hình Cộng đồng
import '../theme/app_theme.dart';
import '../widgets/aurora_nav_bar.dart';
import '../widgets/marvel_app_bar.dart';
import 'auth_screen.dart';
import 'map_screen.dart';
import 'search_screen.dart';
import 'bookmark_screen.dart';
import 'profile_screen.dart';
import 'about_us_screen.dart'; 
import 'guide_screen.dart';    
import 'itinerary_screen.dart'; 

// ── Home Screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  MarvelThemeMode _themeMode = MarvelThemeMode.system;

  bool _isDark(BuildContext ctx) {
    if (_themeMode == MarvelThemeMode.dark) return true;
    if (_themeMode == MarvelThemeMode.light) return false;
    return MediaQuery.of(ctx).platformBrightness == Brightness.dark;
  }

  // Pages corresponding to bottom nav
  Widget _buildPage(int index, bool isDark) {
    switch (index) {
      case 0:
        return _HomePage(
            isDark: isDark,
            themeMode: _themeMode,
            onThemeChanged: (m) => setState(() => _themeMode = m),
            scaffoldKey: _scaffoldKey);
      case 1:
        return MapScreen(isDark: isDark);
      case 2:
        return SearchScreen(isDark: isDark);
      case 3:
        return BookmarkScreen(isDark: isDark);
      case 4:
        return ProfileScreen(
            onAuthChanged: () => setState(() {}), isDark: isDark);
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.light,
    ));

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? AuroraColors.deepSpace : AppColors.cardBg,
      extendBody: true,
      endDrawer: _MarvelDrawer(
        isDark: isDark,
        isLoggedIn: AuthState().isLoggedIn,
        onAuthChanged: () => setState(() {}),
      ),
      body: IndexedStack(
        index: _navIndex,
        children: List.generate(5, (i) => _buildPage(i, isDark)),
      ),
      bottomNavigationBar: AuroraNavBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
    );
  }
}

// ── Home page (index 0) ───────────────────────────────────────────────────────
class _HomePage extends StatefulWidget {
  final bool isDark;
  final MarvelThemeMode themeMode;
  final Function(MarvelThemeMode) onThemeChanged;
  final GlobalKey<ScaffoldState> scaffoldKey;
  const _HomePage(
      {required this.isDark,
      required this.themeMode,
      required this.onThemeChanged,
      required this.scaffoldKey});
  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  final _scrollCtrl = ScrollController();
  bool _isScrolled = false;

  final _reviewSectionKey = GlobalKey();

  final _blogs = const [
    {
      'title': 'Hồ Hoàn Kiếm',
      'location': 'Hoàn Trống, Hoàn Kiếm, Hà Nội,...',
      'reviews': '(10 reviews)',
      'rating': '5',
      'image': 'assets/images/HoHoanKiem.jpg'
    },
    {
      'title': 'Vườn QG Nam Cát Tiên',
      'location': 'Nam Cát Tiên, Tân Phú, Đồng Nai...',
      'reviews': '(8 reviews)',
      'rating': '4',
      'image': 'assets/images/NamCatTien.jpg'
    },
    {
      'title': 'Vịnh Hạ Long',
      'location': 'Hạ Long, Quảng Ninh, Việt Nam...',
      'reviews': '(24 reviews)',
      'rating': '5',
      'image': 'assets/images/VinhHaLong.jpg'
    },
    {
      'title': 'Phố Cổ Hội An',
      'location': 'Minh An, Hội An, Quảng Nam...',
      'reviews': '(18 reviews)',
      'rating': '5',
      'image': 'assets/images/PhoCoHoiAn.jpg'
    },
  ];

  final _destinations = const [
    {'title': 'Hồ Hoàn Kiếm', 'image': 'assets/images/HoHoanKiem.jpg'},
    {'title': 'Lang Biang', 'image': 'assets/images/LangBiang.jpg'},
    {'title': 'Vịnh Hạ Long', 'image': 'assets/images/VinhHaLong.jpg'},
    {'title': 'Phố Cổ Hội An', 'image': 'assets/images/PhoCoHoiAn.jpg'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(() {
      final v = _scrollCtrl.offset > 50;
      if (v != _isScrolled) setState(() => _isScrolled = v);
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToReviews() {
    final ctx = _reviewSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          alignment: 0.0);
    } else {
      _scrollCtrl.animateTo(
        MediaQuery.of(context).size.height * 0.9,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Scaffold(
      backgroundColor: isDark ? AuroraColors.deepSpace : AppColors.cardBg,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 0)),

              // ── Hero ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: _HeroSection(
                  onScrollDown: _scrollToReviews,
                  onAbout: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AboutUsScreen(isDark: isDark)),
                  ),
                  hideScrollIndicator: _isScrolled,
                ),
              ),

              // ── Blog / Review SLIDES ────────────────────────────
              SliverToBoxAdapter(
                key: _reviewSectionKey,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 24, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                          title: 'Blog du lịch',
                          isDark: isDark,
                          onSeeAll: () {}),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 290,
                        child: PageView.builder(
                          controller: PageController(viewportFraction: 0.88),
                          itemCount: _blogs.length,
                          itemBuilder: (_, i) {
                            final b = _blogs[i];
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _BlogSlideCard(
                                title: b['title']!,
                                location: b['location']!,
                                reviewCount: b['reviews']!,
                                rating: double.parse(b['rating']!),
                                imagePath: b['image']!,
                                isDark: isDark,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Điểm đến hấp dẫn ───────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          isDark ? const Color(0xFF0F172A) : AppColors.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                            title: 'Điểm đến hấp dẫn',
                            isDark: isDark,
                            onSeeAll: () {}),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 240,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _destinations.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) {
                              final d = _destinations[i];
                              return _DestinationCard(
                                  title: d['title']!,
                                  imagePath: d['image']!,
                                  isDark: isDark);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Lập lịch trình ──────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: const AssetImage(
                            'assets/images/backgroundlaplich.jpg'),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.35),
                          BlendMode.darken,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Lập lịch trình du lịch dễ\ndàng cho chuyến đi của\nbạn',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            color: Colors.white,
                            height: 1.3,
                            shadows: [
                              Shadow(
                                blurRadius: 8.0,
                                color: Colors.black45,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Colors.white, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text(
                                  'Đơn giản',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Colors.white, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text(
                                  'Khoa học',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Colors.white, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text(
                                  'Thẩm mỹ',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Colors.white, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text(
                                  'Nhắc nhở',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ItineraryScreen(isDark: isDark)),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Lập lịch trình ngay nào',
                              style: TextStyle(
                                color: Color(0xFF00AE2C),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // ── Overlay AppBar ──────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MarvelAppBar(
              isScrolled: _isScrolled,
              isDark: isDark,
              currentTheme: widget.themeMode,
              onThemeChanged: widget.onThemeChanged,
              onMenuTap: () => widget.scaffoldKey.currentState?.openEndDrawer(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero Section ──────────────────────────────────────────────────────────────
class _HeroSection extends StatefulWidget {
  final VoidCallback onScrollDown;
  final VoidCallback onAbout;
  final bool hideScrollIndicator;
  const _HeroSection({
    required this.onScrollDown,
    required this.onAbout,
    required this.hideScrollIndicator,
  });

  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _bounceAnim = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut),
    );
    if (!widget.hideScrollIndicator) {
      _bounceCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _HeroSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hideScrollIndicator == widget.hideScrollIndicator) return;
    if (widget.hideScrollIndicator) {
      _bounceCtrl.stop();
      _bounceCtrl.value = 0;
    } else {
      _bounceCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return SizedBox(
      height: h,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/thumbnailHome2.jpg',
              fit: BoxFit.cover,
              cacheHeight: 1080,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1a472a), Color(0xFF0d1b2a)])),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: h * 0.55,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)]),
              ),
            ),
          ),
          Positioned(
            left: 9,
            right: 9,
            top: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(width: 67, height: 2, color: AppColors.primary),
                  const SizedBox(width: 14),
                  const Text('Hành trình mơ ước',
                      style: AppTextStyles.taglineSmall),
                ]),
                const SizedBox(height: 22),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: [
                        0.0,
                        0.5,
                        1.0
                      ],
                      colors: [
                        Color(0xFF32D445),
                        Color(0xFF28687E),
                        Color(0xFF1F04B3)
                      ]).createShader(b),
                  child: const Text('VIỆT NAM',
                      style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontWeight: FontWeight.w900,
                          fontSize: 46,
                          color: Colors.white,
                          height: 1.2)),
                ),
                const Text('Khơi Nguồn\nTrải Nghiệm,\nLan Tỏa Giá Trị.',
                    style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontWeight: FontWeight.w900,
                        fontSize: 46,
                        color: Colors.white,
                        height: 1.2)),
                const SizedBox(height: 28),
                const Text(
                    'Kết nối đam mê, chia sẻ khoảnh khắc\nvà cùng xây dựng cộng đồng du lịch Việt Nam.\nCùng Marvel lan tỏa vẻ đẹp Việt Nam đến bạn bè quốc tế.',
                    style: AppTextStyles.heroSubtitle),
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: widget.onScrollDown,
                  child: Container(
                      width: 221,
                      height: 68,
                      decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(15)),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('Khám phá nào', style: AppTextStyles.buttonText),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward, size: 26, color: Colors.white),
                        ],
                      )),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: widget.onAbout,
                  child: Container(
                      width: 160,
                      height: 68,
                      decoration: BoxDecoration(
                          color: const Color(0x75000000),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white38)),
                      alignment: Alignment.center,
                      child: const Text('Về chúng tôi',
                          style: AppTextStyles.buttonText)),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 110,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: widget.onScrollDown,
              child: IgnorePointer(
                ignoring: widget.hideScrollIndicator,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: widget.hideScrollIndicator ? 0 : 0.78,
                  child: AnimatedBuilder(
                    animation: _bounceAnim,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(0, _bounceAnim.value),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Cuộn xuống',
                              style: AppTextStyles.scrollDownText),
                          const SizedBox(height: 4),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white60)),
                            child: const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Drawer ────────────────────────────────────────────────────────────────────
class _MarvelDrawer extends StatefulWidget {
  final bool isDark;
  final bool isLoggedIn;
  final VoidCallback? onAuthChanged;
  const _MarvelDrawer(
      {required this.isDark, required this.isLoggedIn, this.onAuthChanged});
  @override
  State<_MarvelDrawer> createState() => _MarvelDrawerState();
}

class _MarvelDrawerState extends State<_MarvelDrawer> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  final _allItems = const [
    {'icon': 'public', 'label': 'Cộng đồng du lịch'},
    {'icon': 'calendar', 'label': 'Lập lịch trình'},
    {'icon': 'explore', 'label': 'Cẩm nang du lịch'},
    {'icon': 'location', 'label': 'Điểm đến hấp dẫn'},
    {'icon': 'dashboard', 'label': 'Tiện ích'},
    {'icon': 'info', 'label': 'Về chúng tôi'},
    {'icon': 'notifications', 'label': 'Thông báo'},
    {'icon': 'settings', 'label': 'Cài đặt và quyền riêng tư'},
    {'icon': 'help', 'label': 'Trợ giúp'},
  ];

  IconData _iconFor(String key) {
    switch (key) {
      case 'public':
        return Icons.public;
      case 'calendar':
        return Icons.calendar_month_outlined;
      case 'explore':
        return Icons.explore_outlined;
      case 'location':
        return Icons.location_on_outlined;
      case 'dashboard':
        return Icons.dashboard_outlined;
      case 'info':
        return Icons.info_outline;
      case 'notifications':
        return Icons.notifications_outlined;
      case 'settings':
        return Icons.settings_outlined;
      case 'help':
        return Icons.help_outline;
      default:
        return Icons.circle;
    }
  }

  List<Map<String, String>> get _filtered => _query.isEmpty
      ? _allItems
      : _allItems
          .where(
              (e) => e['label']!.toLowerCase().contains(_query.toLowerCase()))
          .toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isDark ? const Color(0xFF0F172A) : Colors.white;
    final txt = widget.isDark ? Colors.white : AppColors.black;
    final iconClr = widget.isDark ? Colors.white70 : AppColors.primary;
    const groupHorizontalPadding = 17.0;
    const sectionVerticalSpacing = 8.0;

    return Drawer(
      width: 340,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        color: bg,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  groupHorizontalPadding,
                  16,
                  groupHorizontalPadding,
                  12,
                ),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: widget.isDark
                            ? Colors.white24
                            : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(24),
                    color: widget.isDark
                        ? Colors.white10
                        : const Color(0xFFF5F5F5),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 15,
                        color: txt),
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm...',
                      hintStyle: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 14,
                          color:
                              widget.isDark ? Colors.white38 : AppColors.grey),
                      prefixIcon: Icon(Icons.search, color: iconClr, size: 22),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close, size: 16, color: iconClr),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              })
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  groupHorizontalPadding,
                  sectionVerticalSpacing,
                  groupHorizontalPadding,
                  sectionVerticalSpacing,
                ),
                child: Divider(height: 1),
              ),
              Expanded(
                child: _filtered.isEmpty
                    ? Center(
                        child: Text('Không tìm thấy',
                            style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                color: widget.isDark
                                    ? Colors.white54
                                    : AppColors.grey)))
                    : _query.isNotEmpty
                        ? ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) {
                              final item = _filtered[i];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: groupHorizontalPadding,
                                    vertical: 2),
                                leading: Icon(_iconFor(item['icon']!),
                                    color: iconClr, size: 26),
                                title: Text(item['label']!,
                                    style: TextStyle(
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontSize: 16,
                                        color: txt)),
                                onTap: () {
                                  Navigator.pop(context);
                                  if (item['icon'] == 'public') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => CommunityScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'explore') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => GuideScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'info') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'calendar') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => ItineraryScreen(isDark: widget.isDark)));
                                  }
                                },
                              );
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) {
                              final item = _filtered[i];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: groupHorizontalPadding,
                                    vertical: 2),
                                leading: Icon(_iconFor(item['icon']!),
                                    color: iconClr, size: 26),
                                title: Text(item['label']!,
                                    style: TextStyle(
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontSize: 16,
                                        color: txt)),
                                onTap: () {
                                  Navigator.pop(context);
                                  if (item['icon'] == 'public') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => CommunityScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'explore') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => GuideScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'info') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen(isDark: widget.isDark)));
                                  } else if (item['icon'] == 'calendar') {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => ItineraryScreen(isDark: widget.isDark)));
                                  }
                                },
                              );
                            },
                            separatorBuilder: (_, i) {
                              if (i == 4) {
                                return const Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    groupHorizontalPadding,
                                    sectionVerticalSpacing,
                                    groupHorizontalPadding,
                                    sectionVerticalSpacing,
                                  ),
                                  child: Divider(height: 1),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  groupHorizontalPadding,
                  sectionVerticalSpacing,
                  groupHorizontalPadding,
                  sectionVerticalSpacing,
                ),
                child: Divider(height: 1),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  groupHorizontalPadding,
                  16,
                  groupHorizontalPadding,
                  16,
                ),
                child: widget.isLoggedIn
                    ? Row(
                        children: [
                          CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  AppColors.primary.withOpacity(0.15),
                              child:
                                  Icon(Icons.person, size: 24, color: iconClr)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(AuthState().username,
                                  style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: txt))),
                          TextButton.icon(
                            onPressed: () {
                              AuthState().logout();
                              Navigator.pop(context);
                              widget.onAuthChanged?.call();
                              setState(() {});
                            },
                            icon: const Icon(Icons.logout,
                                color: Colors.red, size: 18),
                            label: const Text('Đăng xuất',
                                style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    color: Colors.red,
                                    fontSize: 13)),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                final ok = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoginScreen()));
                                if (!mounted) return;
                                if (ok == true) widget.onAuthChanged?.call();
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12)),
                              child: const Text('Đăng nhập',
                                  style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: Colors.white)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                final ok = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const RegisterScreen()));
                                if (!mounted) return;
                                if (ok == true) widget.onAuthChanged?.call();
                              },
                              style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: AppColors.primary),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12)),
                              child: const Text('Đăng ký',
                                  style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: AppColors.primary)),
                            ),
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

// ── Blog Slide Card ───────────────────────────────────────────────────────────
class _BlogSlideCard extends StatelessWidget {
  final String title, location, reviewCount, imagePath;
  final double rating;
  final bool isDark;
  const _BlogSlideCard(
      {required this.title,
      required this.location,
      required this.reviewCount,
      required this.rating,
      required this.imagePath,
      required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  cacheWidth: 600,
                  errorBuilder: (_, __, ___) => Container(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE8F5E9),
                    child: Icon(Icons.landscape,
                        size: 60,
                        color: isDark ? Colors.white24 : Colors.grey.shade400),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.6, 1.0],
                          colors: [Colors.transparent, Color(0xAA000000)]),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.star,
                          color: Color(0xFFFFD700), size: 14),
                      const SizedBox(width: 3),
                      Text(rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Colors.white)),
                      const SizedBox(width: 4),
                      Text(reviewCount,
                          style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 10,
                              color: Colors.white70)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.primaryLight)),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: AppColors.grey),
                        const SizedBox(width: 2),
                        Expanded(
                            child: Text(location,
                                style: const TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 11,
                                    color: AppColors.grey),
                                overflow: TextOverflow.ellipsis)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('Xem',
                      style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  final bool isDark;
  const _SectionHeader(
      {required this.title, this.onSeeAll, required this.isDark});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(width: 3, height: 25, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(title,
              style: AppTextStyles.sectionTitle
                  .copyWith(color: isDark ? Colors.white : AppColors.black)),
          const Spacer(),
          GestureDetector(
            onTap: onSeeAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white10
                    : Colors.white.withOpacity(0.3),
                border: Border.all(
                    color: isDark ? Colors.white30 : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(children: [
                Text('Tất cả',
                    style: AppTextStyles.seeAllText.copyWith(
                        color:
                            isDark ? Colors.white70 : AppColors.primaryLight)),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right,
                    color: isDark ? Colors.white70 : AppColors.primaryLight,
                    size: 14),
              ]),
            ),
          ),
        ],
      );
}

// ── Destination Card ──────────────────────────────────────────────────────────
class _DestinationCard extends StatelessWidget {
  final String title, imagePath;
  final bool isDark;
  const _DestinationCard(
      {required this.title, required this.imagePath, required this.isDark});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              width: 200,
              height: 195,
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                cacheWidth: 400,
                errorBuilder: (_, __, ___) => Container(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE0E0E0),
                  child: Icon(Icons.landscape,
                      size: 60, color: isDark ? Colors.white24 : Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
              width: 200,
              child: Text(title,
                  style: AppTextStyles.cardTitle.copyWith(
                      color: isDark ? Colors.white : AppColors.primaryLight),
                  textAlign: TextAlign.center)),
        ],
      );
}