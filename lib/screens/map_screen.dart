import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../theme/app_theme.dart';

class SubDestination {
  final String id;
  final String name;
  final String imageUrl;

  SubDestination({required this.id, required this.name, required this.imageUrl});
}

class TouristSpot {
  final String id;
  final String name;
  final String province;
  final String description;
  final LatLng location;
  final String imageUrl;
  final List<SubDestination> subDestinations;

  TouristSpot({
    required this.id,
    required this.name,
    required this.province,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.subDestinations,
  });
}

final List<TouristSpot> kSpots = [
  TouristSpot(
    id: '1',
    name: 'Vịnh Hạ Long',
    province: 'Quảng Ninh',
    description: 'Di sản thiên nhiên thế giới UNESCO.',
    location: const LatLng(20.9101, 107.1839),
    imageUrl: 'assets/images/VinhHaLong.jpg',
    subDestinations: [
      SubDestination(id: '1_1', name: 'Đảo Ti Tốp', imageUrl: 'https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=300&q=80'),
      SubDestination(id: '1_2', name: 'Hang Sửng Sốt', imageUrl: 'https://images.unsplash.com/photo-1550570081-01f1f26a11e1?auto=format&fit=crop&w=300&q=80'),
    ],
  ),
  TouristSpot(
    id: '2',
    name: 'Hồ Hoàn Kiếm',
    province: 'Hà Nội',
    description: 'Trái tim của Thủ đô Hà Nội.',
    location: const LatLng(21.0285, 105.8522),
    imageUrl: 'assets/images/HoHoanKiem.jpg',
    subDestinations: [
      SubDestination(id: '2_1', name: 'Đền Ngọc Sơn', imageUrl: 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&w=300&q=80'),
      SubDestination(id: '2_2', name: 'Cầu Thê Húc', imageUrl: 'https://images.unsplash.com/photo-1599708153386-62bf0f0322ba?auto=format&fit=crop&w=300&q=80'),
    ],
  ),
  TouristSpot(
    id: '3',
    name: 'Phố Cổ Hội An',
    province: 'Quảng Nam',
    description: 'Đô thị cổ được UNESCO công nhận.',
    location: const LatLng(15.8801, 108.3380),
    imageUrl: 'assets/images/PhoCoHoiAn.jpg',
    subDestinations: [
      SubDestination(id: '3_1', name: 'Chùa Cầu', imageUrl: 'https://images.unsplash.com/photo-1583417646702-8ce13b484501?auto=format&fit=crop&w=300&q=80'),
      SubDestination(id: '3_2', name: 'Sông Hoài', imageUrl: 'https://images.unsplash.com/photo-1583417646702-8ce13b484501?auto=format&fit=crop&w=300&q=80'),
    ],
  ),
  TouristSpot(
    id: '4',
    name: 'Đà Lạt',
    province: 'Lâm Đồng',
    description: 'Thành phố ngàn hoa với khí hậu mát mẻ quanh năm.',
    location: const LatLng(11.9404, 108.4583),
    imageUrl: 'assets/images/LangBiang.jpg',
    subDestinations: [
      SubDestination(id: '4_1', name: 'Thung lũng tình yêu', imageUrl: 'https://images.unsplash.com/photo-1589139363065-1d07c3d253f9?auto=format&fit=crop&w=300&q=80'),
      SubDestination(id: '4_2', name: 'Hồ Xuân Hương', imageUrl: 'https://images.unsplash.com/photo-1614088924037-3ca1029c0b11?auto=format&fit=crop&w=300&q=80'),
    ],
  ),
  TouristSpot(
    id: '5',
    name: 'Nam Cát Tiên',
    province: 'Đồng Nai',
    description: 'Vườn quốc gia Nam Cát Tiên.',
    location: const LatLng(11.4285, 107.4281),
    imageUrl: 'assets/images/NamCatTien.jpg',
    subDestinations: [
      SubDestination(id: '5_1', name: 'Bàu Sấu', imageUrl: 'https://images.unsplash.com/photo-1542385151-efd9000785a0?auto=format&fit=crop&w=300&q=80'),
      SubDestination(id: '5_2', name: 'Đảo Tiên', imageUrl: 'https://images.unsplash.com/photo-1542385151-efd9000785a0?auto=format&fit=crop&w=300&q=80'),
    ],
  ),
];

class MapScreen extends StatefulWidget {
  final bool isDark;
  const MapScreen({super.key, this.isDark = false});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => _isLoadingLocation = false);
    }
  }

  void _showBottomSheet(TouristSpot spot) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _BottomSheetContent(
          spot: spot,
          currentPosition: _currentPosition,
          isDark: widget.isDark,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark ? AuroraColors.deepSpace : const Color(0xFFF0F4F0),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(16.047079, 108.206230), // Center of Vietnam
              initialZoom: 5.5,
              maxZoom: 18.0,
              minZoom: 3.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.marvel.travel',
              ),
              MarkerLayer(
                markers: kSpots.map((spot) {
                  return Marker(
                    point: spot.location,
                    width: 60,
                    height: 60,
                    child: GestureDetector(
                      onTap: () => _showBottomSheet(spot),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            )
                          ],
                        ),
                        child: ClipOval(
                          child: spot.imageUrl.startsWith('http')
                              ? Image.network(spot.imageUrl, fit: BoxFit.cover)
                              : Image.asset(spot.imageUrl, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
            ],
          ),
          
          // Header Overlay
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Bản đồ du lịch',
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro', // Fallback
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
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
}

class _BottomSheetContent extends StatefulWidget {
  final TouristSpot spot;
  final Position? currentPosition;
  final bool isDark;

  const _BottomSheetContent({
    required this.spot,
    this.currentPosition,
    this.isDark = false,
  });

  @override
  State<_BottomSheetContent> createState() => _BottomSheetContentState();
}

class _BottomSheetContentState extends State<_BottomSheetContent> {
  String _travelTime = "Đang tính toán thời gian đến đây...";
  final Set<String> _selectedSubDestinations = {};

  @override
  void initState() {
    super.initState();
    _fetchTravelTime();
  }

  Future<void> _fetchTravelTime() async {
    if (widget.currentPosition == null) {
      setState(() {
        _travelTime = "Chưa xác định được vị trí của bạn";
      });
      return;
    }

    final url = Uri.parse(
        'http://router.project-osrm.org/route/v1/driving/${widget.currentPosition!.longitude},${widget.currentPosition!.latitude};${widget.spot.location.longitude},${widget.spot.location.latitude}?overview=false');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final durationInSeconds = data['routes'][0]['duration'] as double;
          final hours = (durationInSeconds / 3600).floor();
          final minutes = ((durationInSeconds % 3600) / 60).round();
          setState(() {
            if (hours > 0) {
              _travelTime = "Cách bạn khoảng $hours giờ $minutes phút";
            } else {
              _travelTime = "Cách bạn khoảng $minutes phút";
            }
          });
          return;
        }
      }
    } catch (e) {
      // Ignore network errors
    }
    
    if (mounted) {
      setState(() {
        _travelTime = "Không thể tính thời gian di chuyển";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final subtitleColor = widget.isDark ? Colors.white70 : Colors.grey.shade700;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              widget.spot.name,
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          
          // Travel Time
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Icon(Icons.directions_car, size: 18, color: widget.isDark ? Colors.blue.shade300 : Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _travelTime,
                    style: TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 14,
                      color: subtitleColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Sub-destinations Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              "Các điểm tham quan chi tiết",
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Horizontal List
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.spot.subDestinations.length,
              itemBuilder: (context, index) {
                final subDest = widget.spot.subDestinations[index];
                final isSelected = _selectedSubDestinations.contains(subDest.id);
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedSubDestinations.remove(subDest.id);
                      } else {
                        _selectedSubDestinations.add(subDest.id);
                      }
                    });
                  },
                  child: Container(
                    width: 140,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: subDest.imageUrl.startsWith('http')
                              ? Image.network(subDest.imageUrl, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                              : Image.asset(subDest.imageUrl, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black54],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Text(
                            subDest.name,
                            style: const TextStyle(
                              fontFamily: 'BeVietnamPro',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.blue : Colors.white.withOpacity(0.5),
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          
          // Action Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: _selectedSubDestinations.isEmpty ? null : () {
                  final selectedNames = widget.spot.subDestinations
                      .where((s) => _selectedSubDestinations.contains(s.id))
                      .map((s) => s.name)
                      .join(', ');
                      
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã tạo lịch trình với: $selectedNames', style: const TextStyle(fontFamily: 'BeVietnamPro')),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                  
                  debugPrint('Tạo lịch trình từ: $selectedNames');
                },
                child: const Text(
                  'Tạo lịch trình từ các điểm đã chọn',
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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
