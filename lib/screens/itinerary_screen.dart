import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import '../theme/app_theme.dart';
import 'my_itineraries_screen.dart'; // Import file này để lấy ItineraryState

class ItineraryScreen extends StatefulWidget {
  final bool isDark;
  const ItineraryScreen({super.key, this.isDark = false});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  String _destination = '';
  DateTimeRange? _dateRange;
  int _guestCount = 1;
  String _selectedStyle = 'Khám phá';

  final List<String> _styles = [
    'Khám phá',
    'Nghỉ dưỡng',
    'Check-in ảo',
    'Văn hóa',
    'Tiết kiệm',
    'Sang trọng'
  ];

  Future<void> _pickDateRange() async {
    final DateTime now = DateTime.now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dateRange ?? DateTimeRange(start: now, end: now.add(const Duration(days: 2))),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            colorScheme: widget.isDark
                ? ColorScheme.dark(
                    primary: AppColors.primary,          // Màu chủ đạo (Xanh lá)
                    onPrimary: Colors.white,             // Màu chữ trên nền Xanh
                    surface: const Color(0xFF0F172A),    // Màu nền của bảng (Dark)
                    onSurface: Colors.white,             // Màu chữ/số trên nền (Dark)
                  )
                : ColorScheme.light(
                    primary: AppColors.primary,          // Màu chủ đạo (Xanh lá)
                    onPrimary: Colors.white,             // Màu chữ trên nền Xanh
                    surface: Colors.white,               // Màu nền của bảng (Light)
                    onSurface: Colors.black87,           
                  ),
            dialogBackgroundColor: widget.isDark ? const Color(0xFF0F172A) : Colors.white,
            scaffoldBackgroundColor: widget.isDark ? const Color(0xFF0F172A) : Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  // Hàm xử lý lưu lịch trình
  void _createItinerary() {
    if (_destination.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập điểm đến!'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_dateRange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn thời gian!'), backgroundColor: Colors.red),
      );
      return;
    }

    // Tính toán số Ngày và số Đêm
    int days = _dateRange!.end.difference(_dateRange!.start).inDays + 1;
    int nights = days > 1 ? days - 1 : 0;
    
    // Định dạng chuỗi ngày tháng
    String dateStr = '${DateFormat('dd/MM/yyyy').format(_dateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_dateRange!.end)}';
    String durationStr = '$days Ngày $nights Đêm';

    // Tạo Object Itinerary mới
    final newItinerary = Itinerary(
      title: 'Hành trình $_selectedStyle: $_destination', // Tiêu đề tạo tự động
      destination: _destination,
      date: dateStr,
      duration: durationStr,
      imagePath: 'assets/images/backgroundlaplich.jpg', // Có thể thêm logic gán ảnh ngẫu nhiên sau
      isUpcoming: true,
    );

    // Lưu vào Global State
    ItineraryState().addItinerary(newItinerary);

    // Chuyển luôn sang màn hình Lịch trình của tôi để xem kết quả
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MyItinerariesScreen(isDark: widget.isDark)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final textColor = isDark ? Colors.white : AppColors.black;
    final bgColor = isDark ? AuroraColors.deepSpace : const Color(0xFFF5F7F5);
    final cardColor = isDark ? const Color(0xFF0F172A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // ── Ảnh bìa & App Bar ──
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              title: const Text(
                'Tạo lịch trình mới',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 20,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2))],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/backgroundlaplich.jpg', 
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.7)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Form nhập thông tin ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text('Bạn muốn đi đâu?', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: textColor)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: TextField(
                      style: TextStyle(fontFamily: AppTextStyles.fontFamily, color: textColor),
                      onChanged: (v) => _destination = v,
                      decoration: InputDecoration(
                        hintText: 'Nhập tên thành phố, địa điểm...',
                        hintStyle: TextStyle(fontFamily: AppTextStyles.fontFamily, color: isDark ? Colors.white38 : AppColors.grey),
                        prefixIcon: const Icon(Icons.location_on_rounded, color: AppColors.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Thời gian
                  Text('Thời gian chuyến đi', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: textColor)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickDateRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _dateRange == null
                                  ? 'Chọn ngày đi - ngày về'
                                  : '${DateFormat('dd/MM/yyyy').format(_dateRange!.start)}  -  ${DateFormat('dd/MM/yyyy').format(_dateRange!.end)}',
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 15,
                                color: _dateRange == null ? (isDark ? Colors.white38 : AppColors.grey) : textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Số người
                  Text('Số lượng người', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: textColor)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.group_rounded, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Text('Hành khách', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 15, color: textColor)),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => setState(() { if (_guestCount > 1) _guestCount--; }),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isDark ? Colors.white38 : Colors.grey.shade300)),
                                child: Icon(Icons.remove, size: 16, color: textColor),
                              ),
                            ),
                            SizedBox(
                              width: 30,
                              child: Text(
                                '$_guestCount',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: textColor),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() { _guestCount++; }),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary.withOpacity(0.1)),
                                child: const Icon(Icons.add, size: 16, color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Phong cách du lịch
                  Text('Phong cách du lịch', style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: textColor)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _styles.map((style) {
                      final isSelected = style == _selectedStyle;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedStyle = style),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? AppColors.primary : (isDark ? Colors.white24 : Colors.grey.shade300)),
                            boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : [],
                          ),
                          child: Text(
                            style,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? Colors.white : textColor,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            // Đã đổi Logic OnPressed gọi hàm _createItinerary()
            onPressed: _createItinerary,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: AppColors.primary.withOpacity(0.4),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Tạo lịch trình tự động',
                  style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}