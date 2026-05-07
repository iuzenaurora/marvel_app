import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Model & Quản lý State ────────────────────────────────────────────────────
class Itinerary {
  final String title;
  final String destination;
  final String date;
  final String duration;
  final String imagePath;
  final bool isUpcoming;

  Itinerary({
    required this.title,
    required this.destination,
    required this.date,
    required this.duration,
    required this.imagePath,
    required this.isUpcoming,
  });
}

// Lớp quản lý trạng thái lịch trình toàn cục (Singleton)
class ItineraryState extends ChangeNotifier {
  static final ItineraryState _i = ItineraryState._();
  factory ItineraryState() => _i;
  ItineraryState._();

  // Dữ liệu mẫu ban đầu (Bạn có thể để list rỗng nếu muốn app bắt đầu từ con số 0)
  final List<Itinerary> _itineraries = [
    Itinerary(
      title: 'Khám phá kỳ quan vịnh biển',
      destination: 'Vịnh Hạ Long, Quảng Ninh',
      date: '15/08 - 18/08/2026',
      duration: '4 Ngày 3 Đêm',
      imagePath: 'assets/images/VinhHaLong.jpg',
      isUpcoming: true,
    ),
  ];

  List<Itinerary> get itineraries => _itineraries;

  // Hàm thêm lịch trình mới
  void addItinerary(Itinerary itinerary) {
    _itineraries.insert(0, itinerary); // Thêm vào đầu danh sách
    notifyListeners(); // Thông báo cho UI cập nhật
  }
}

// ── Giao diện chính ──────────────────────────────────────────────────────────
class MyItinerariesScreen extends StatelessWidget {
  final bool isDark;
  const MyItinerariesScreen({super.key, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : AppColors.black;
    final bgColor = isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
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
          'Lịch trình của tôi',
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: textColor,
          ),
        ),
      ),
      // Lắng nghe sự thay đổi của ItineraryState để tự động cập nhật UI
      body: AnimatedBuilder(
        animation: ItineraryState(),
        builder: (context, _) {
          final allItems = ItineraryState().itineraries;
          final upcoming = allItems.where((i) => i.isUpcoming).toList();
          final past = allItems.where((i) => !i.isUpcoming).toList();

          if (allItems.isEmpty) {
            return _buildEmptyState(textColor);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (upcoming.isNotEmpty) ...[
                Text('Sắp diễn ra', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w800, fontSize: 18, color: textColor)),
                const SizedBox(height: 12),
                ...upcoming.map((item) => _ItineraryCard(itinerary: item, isDark: isDark)),
                const SizedBox(height: 24),
              ],
              if (past.isNotEmpty) ...[
                Text('Đã hoàn thành', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w800, fontSize: 18, color: textColor)),
                const SizedBox(height: 12),
                ...past.map((item) => _ItineraryCard(itinerary: item, isDark: isDark)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined, size: 64, color: isDark ? Colors.white54 : AppColors.grey),
          const SizedBox(height: 16),
          Text(
            'Chưa có lịch trình nào',
            style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy tạo lịch trình đầu tiên cho chuyến đi của bạn!',
            style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: isDark ? Colors.white54 : AppColors.grey),
          ),
        ],
      ),
    );
  }
}

// ── Widget Thẻ Lịch Trình ────────────────────────────────────────────────────
class _ItineraryCard extends StatelessWidget {
  final Itinerary itinerary;
  final bool isDark;

  const _ItineraryCard({required this.itinerary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.black;
    final subColor = isDark ? Colors.white60 : AppColors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        children: [
          SizedBox(
            height: 120,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  itinerary.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: isDark ? const Color(0xFF334155) : const Color(0xFFE8F5E9)),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        itinerary.duration,
                        style: const TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, color: Colors.white, fontSize: 13),
                      ),
                      if (!itinerary.isUpcoming)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                          child: const Text('Đã đi', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 11, color: Colors.white)),
                        )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itinerary.title,
                  style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w800, fontSize: 18, color: textColor),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Expanded(child: Text(itinerary.destination, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: subColor))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.calendar_month_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(itinerary.date, style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 14, color: subColor)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Xem chi tiết', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}