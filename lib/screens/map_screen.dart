import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/visit_record.dart';
import '../services/visit_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  List<VisitRecord> _visits = [];
  VisitRecord? _selectedVisit;
  LatLng? _currentLocation;
  bool _loadingLocation = false;
  double _currentZoom = 10.0;

  static const _defaultCenter = LatLng(35.6762, 139.6503); // 東京
  static const _primaryColor = Color(0xFFAD1457);

  @override
  void initState() {
    super.initState();
    _loadVisits();
    _fetchCurrentLocation();
  }

  void _loadVisits() {
    setState(() => _visits = VisitService.getAllVisits());
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _loadingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() => _loadingLocation = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _loadingLocation = false;
      });
    } catch (_) {
      setState(() => _loadingLocation = false);
    }
  }

  void _moveToCurrentLocation() {
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 14.0);
      setState(() => _currentZoom = 14.0);
    } else {
      _fetchCurrentLocation().then((_) {
        if (_currentLocation != null) {
          _mapController.move(_currentLocation!, 14.0);
          setState(() => _currentZoom = 14.0);
        }
      });
    }
  }

  void _zoomIn() {
    final newZoom = (_currentZoom + 1).clamp(1.0, 18.0);
    _mapController.move(_mapController.camera.center, newZoom);
    setState(() => _currentZoom = newZoom);
  }

  void _zoomOut() {
    final newZoom = (_currentZoom - 1).clamp(1.0, 18.0);
    _mapController.move(_mapController.camera.center, newZoom);
    setState(() => _currentZoom = newZoom);
  }

  @override
  Widget build(BuildContext context) {
    final visitsWithLocation = _visits
        .where((v) => v.latitude != null && v.longitude != null)
        .toList();

    // 初期表示：参拝記録があればそこ、なければ東京
    final initialCenter = visitsWithLocation.isNotEmpty
        ? LatLng(visitsWithLocation.first.latitude!, visitsWithLocation.first.longitude!)
        : _defaultCenter;

    return Scaffold(
      body: Stack(
        children: [
          // 地図本体
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: _currentZoom,
              onTap: (_, __) => setState(() => _selectedVisit = null),
              onPositionChanged: (pos, _) {
                setState(() => _currentZoom = pos.zoom);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sanpaimusubi.app',
              ),

              // 現在地の青丸
              if (_currentLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentLocation!,
                      width: 20,
                      height: 20,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withAlpha(80),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

              // 参拝神社ピン
              MarkerLayer(
                markers: visitsWithLocation.map((visit) {
                  final isSelected = _selectedVisit?.id == visit.id;
                  return Marker(
                    point: LatLng(visit.latitude!, visit.longitude!),
                    width: isSelected ? 60 : 46,
                    height: isSelected ? 60 : 46,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedVisit = visit);
                        _mapController.move(
                          LatLng(visit.latitude!, visit.longitude!),
                          _currentZoom < 12 ? 13.0 : _currentZoom,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? _primaryColor : _primaryColor.withAlpha(210),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryColor.withAlpha(isSelected ? 120 : 60),
                              blurRadius: isSelected ? 12 : 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '⛩',
                            style: TextStyle(fontSize: isSelected ? 26 : 20),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ヘッダー（神社数バッジ）
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(15),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Text('⛩', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(
                            '参拝マップ',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_visits.length}社',
                              style: GoogleFonts.notoSerifJp(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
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

          // 右側：ズーム＋現在地ボタン
          Positioned(
            right: 16,
            bottom: _selectedVisit != null ? 160 : 30,
            child: Column(
              children: [
                // ズームイン
                _buildMapButton(
                  icon: Icons.add,
                  onTap: _zoomIn,
                ),
                const SizedBox(height: 8),
                // ズームアウト
                _buildMapButton(
                  icon: Icons.remove,
                  onTap: _zoomOut,
                ),
                const SizedBox(height: 12),
                // 現在地
                _buildMapButton(
                  icon: _loadingLocation
                      ? Icons.hourglass_empty
                      : Icons.my_location,
                  onTap: _moveToCurrentLocation,
                  color: _currentLocation != null ? Colors.blue : Colors.grey[600]!,
                ),
              ],
            ),
          ),

          // 記録なしの案内
          if (_visits.isEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⛩', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(
                      'まだ参拝記録がありません',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'お参りを記録するとマップにピンが立ちます',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          // 選択した神社の詳細カード
          if (_selectedVisit != null)
            Positioned(
              bottom: 20,
              left: 16,
              right: 72,
              child: _buildVisitCard(_selectedVisit!),
            ),
        ],
      ),
    );
  }

  Widget _buildMapButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.grey,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  Widget _buildVisitCard(VisitRecord visit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFCE4EC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(child: Text('⛩', style: TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.shrineName,
                  style: GoogleFonts.notoSerifJp(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${visit.date.year}年${visit.date.month}月${visit.date.day}日 · ${visit.rokuyo}',
                  style: GoogleFonts.notoSerifJp(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '📷 ${visit.photoPaths.length}枚',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 11,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: List.generate(5, (i) => Text(
                        i < visit.mood ? '★' : '☆',
                        style: TextStyle(
                          fontSize: 11,
                          color: i < visit.mood ? Colors.amber : Colors.grey[300],
                        ),
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
