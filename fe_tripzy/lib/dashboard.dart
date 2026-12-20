import 'package:flutter/material.dart';

import '../components/custom_bottom_nav.dart';
import '../components/chat_bot_fab.dart';
import 'components/tripzy_app_bar.dart';
import 'detail_trip.dart';
import 'services/auth_service.dart';
import 'services/trip_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final AuthService _authService = AuthService();
  final TripService _tripService = TripService();

  String _userName = 'Traveler';
  String _selectedSort = 'NEWEST';
  int _totalTrips = 0;
  bool _isLoadingTrips = true;
  String? _tripError;
List<Map<String, dynamic>> _trips = [];  
Map<String, String> _authHeaders = {};

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final headers = await _tripService.getAuthHeaders();
    if (mounted) setState(() => _authHeaders = headers);
    await Future.wait([_loadUser(), _loadTrips()]);
  }

  Future<void> _loadUser() async {
    try {
      final me = await _authService.getMe();
      final name = me['name']?.toString().trim();
      if (mounted && name != null && name.isNotEmpty) {
        setState(() => _userName = name.split(' ').first);
      }
    } catch (_) {
      // Abaikan jika gagal memuat nama user di sapaan
    }
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoadingTrips = true;
      _tripError = null;
    });
    try {
      final res = await _tripService.getTrips(
        sort: _selectedSort,
        page: 1,
        limit: 10,
      );
      final rawItems = res['items'] ?? res['data'] ?? [];
      final items = (rawItems is List ? rawItems : [])
          .whereType()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      final meta = res['meta'];
      final total = res['total'] ??
          (meta is Map ? meta['total'] : null) ??
          items.length;

      if (!mounted) return;
      setState(() {
        _trips = items;
        _totalTrips = total is num ? total.toInt() : items.length;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _tripError = e.toString());
    } finally {
      if (mounted) setState(() => _isLoadingTrips = false);
    }
  }

  String _formatRupiah(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '0')?.toInt() ?? 0;
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return 'Rp $buffer';
  }

  String? _resolveTripImageUrl(Map<String, dynamic> trip) {
    final tripId = trip['id']?.toString();
    if (tripId == null || tripId.isEmpty) return null;

    final cover = trip['coverImage'] ?? trip['primaryImage'] ?? trip['thumbnail'];
    if (cover is Map && cover['id'] != null) {
      return _tripService.imageUrl(tripId, cover['id'].toString());
    }
    if (cover is String && cover.startsWith('http')) {
      return cover;
    }

    final images = trip['images'];
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      if (first is Map && first['id'] != null) {
        return _tripService.imageUrl(tripId, first['id'].toString());
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: const TripzyAppBar(
        showBackButton: true,
        showNotificationBadge: true,
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _initData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBF5FA),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: primaryColor,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Jawa & Bali',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$_totalTrips TRIP TERSEDIA',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Halo, $_userName 👋',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Siap jelajahi surga tersembunyi pekan ini?',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  _buildTripzyCustomizer(),
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Jelajah Open Trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/jelajah'),
                          child: Text(
                            'Lihat Semua',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _buildSortChip('Terbaru', 'NEWEST'),
                        _buildSortChip('Termurah', 'CHEAPEST'),
                        _buildSortChip('Terlama', 'OLDEST'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    height: 275,
                    child: _buildTripCarousel(),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 16,
            right: 16,
            child: ChatBotFab(
              onPressed: () {
                Navigator.pushNamed(context, '/chatbot');
              },
            ),
          ),
        ],
      ),
      floatingActionButton: const CustomLensFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }

  Widget _buildTripCarousel() {
    if (_isLoadingTrips) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_tripError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _tripError!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _loadTrips,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_trips.isEmpty) {
      return Center(
        child: Text(
          'Belum ada open trip yang tersedia saat ini.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      );
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _trips.length,
      separatorBuilder: (_, _) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        final trip = _trips[index];
        final tripId = trip['id']?.toString() ?? '';
        final title = trip['title']?.toString() ?? 'Paket Open Trip';
        final bureau = trip['bureau'];
        final bureauName = bureau is Map
            ? (bureau['name']?.toString() ?? 'Biro Mitra')
            : (trip['bureauName']?.toString() ?? 'Biro Mitra');
        final price = _formatRupiah(trip['price']);
        final seats = trip['remainingSeats'] ??
            trip['availableSeats'] ??
            trip['capacity'];
        final sisaKursi = seats != null ? 'Sisa $seats Kursi' : 'Tersedia';
        final rating = trip['rating']?.toString() ?? 'Baru';
        final imageUrl = _resolveTripImageUrl(trip);

        return _buildTripCard(
          tripId: tripId,
          title: title,
          biro: bureauName,
          price: price,
          rating: rating,
          sisaKursi: sisaKursi,
          imageUrl: imageUrl,
        );
      },
    );
  }

  Widget _buildTripzyCustomizer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRIPZY CUSTOMIZER',
            style: TextStyle(
              color: primaryColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Punya Rencana Trip Sendiri?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Buat request trip kustom & terima penawaran biro terbaik dalam 24 jam.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/request_trip_page'),
            icon: const Icon(
              Icons.add_circle_outline,
              size: 16,
              color: Colors.white,
            ),
            label: const Text(
              'Request Trip',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label, String sortValue) {
    final isSelected = _selectedSort == sortValue;
    return GestureDetector(
      onTap: () {
        if (_selectedSort == sortValue) return;
        setState(() => _selectedSort = sortValue);
        _loadTrips();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard({
    required String tripId,
    required String title,
    required String biro,
    required String price,
    required String rating,
    required String sisaKursi,
    required String? imageUrl,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DetailTripPage(),
            settings: RouteSettings(arguments: tripId),
          ),
        );
      },
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          headers: _authHeaders,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 120,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.landscape_outlined,
                                color: Colors.grey,
                                size: 36,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          height: 120,
                          width: double.infinity,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Icon(
                              Icons.landscape_outlined,
                              color: Colors.grey,
                              size: 36,
                            ),
                          ),
                        ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Open Trip',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          sisaKursi,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    biro,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mulai dari',
                            style: TextStyle(fontSize: 8, color: Colors.grey),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                price,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                  fontSize: 12,
                                ),
                              ),
                              const Text(
                                '/org',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF5FA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Detail',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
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