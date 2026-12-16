import 'package:flutter/material.dart';

import 'services/auth_service.dart' hide JsonMap;
import 'services/bureau_operations_service.dart';
import 'bureau_trip_detail_page.dart';

class BureauDashboardPage extends StatefulWidget {
  const BureauDashboardPage({super.key});

  @override
  State<BureauDashboardPage> createState() => _BureauDashboardPageState();
}

class _BureauDashboardPageState extends State<BureauDashboardPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final AuthService _authService = AuthService();
  final BureauOperationsService _opsService = BureauOperationsService();

  Map<String, dynamic>? _bureau;
  List<JsonMap> _trips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBureauData();
  }

  Future<void> _loadBureauData() async {
    setState(() => _isLoading = true);
    try {
      final bureau = await _authService.getMyBureau();
      List<JsonMap> trips = [];
      try {
        trips = await _opsService.getMyTrips();
      } catch (_) {
        // Tetap tampilkan dashboard jika list trip belum ada / gagal dimuat
      }
      if (!mounted) return;
      setState(() {
        _bureau = bureau;
        _trips = trips;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openCreateTrip() async {
    final created = await Navigator.pushNamed(context, '/bureau_create_trip');
    if (created == true) {
      _loadBureauData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final companyName = _bureau?['companyName'] ?? 'Mitra Biro Tripzy';
    final city = _bureau?['city'] ?? '-';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    companyName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified,
                  color: Colors.lightBlueAccent,
                  size: 16,
                ),
              ],
            ),
            Text(
              'Mode Mitra Biro • $city',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/dashboard',
                  (route) => false,
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.15),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.swap_horiz, size: 16),
              label: const Text(
                'Mode Wisatawan',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _loadBureauData,
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ringkasan Statistik Operasional
                    _buildSummaryGrid(),
                    const SizedBox(height: 20),

                    // Menu Operasional Biro
                    const Text(
                      'OPERASIONAL BIRO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildActionGrid(),
                    const SizedBox(height: 20),

                    // Daftar Trip Aktif Biro
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PAKET TRIP AKTIF',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                            letterSpacing: 0.8,
                          ),
                        ),
                        TextButton(
                          onPressed: _openCreateTrip,
                          child: Text(
                            '+ Buat Trip Baru',
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _trips.isEmpty
                        ? _buildEmptyTripPlaceholder()
                        : _buildTripList(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTrip,
        backgroundColor: accentColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Buat Paket Trip',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Trip Aktif',
            value: '${_trips.length}',
            icon: Icons.tour_outlined,
            color: primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: 'Total Peserta',
            value: '0',
            icon: Icons.groups_outlined,
            color: const Color(0xFF0284C7),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: 'Pesanan Baru',
            value: '0',
            icon: Icons.receipt_long_outlined,
            color: accentColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildQuickMenu(
            icon: Icons.add_location_alt_outlined,
            label: 'Buat Trip',
            onTap: _openCreateTrip,
          ),
          _buildQuickMenu(
            icon: Icons.local_offer_outlined,
            label: 'Tawarkan Trip',
            onTap: () => Navigator.pushNamed(context, '/bureau_offers'),
          ),
          _buildQuickMenu(
            icon: Icons.chat_bubble_outline,
            label: 'Chat Masuk',
            onTap: () => Navigator.pushNamed(context, '/bureau_chat'),
          ),
          _buildQuickMenu(
            icon: Icons.qr_code_scanner,
            label: 'Check-in',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Pilih paket trip untuk melakukan check-in peserta.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickMenu({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _trips.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final trip = _trips[i];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BureauTripDetailPage(trip: trip),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.landscape_outlined, color: primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip['title'] ?? 'Paket Open Trip',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${trip['destination'] ?? '-'} • Kuota ${trip['quota'] ?? 0} org',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${trip['price'] ?? 0} / orang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyTripPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.travel_explore, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          const Text(
            'Belum ada paket trip aktif',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'Mulai buat paket open trip pertama Anda agar muncul di beranda wisatawan.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
