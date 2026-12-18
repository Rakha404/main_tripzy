import 'package:flutter/material.dart';

import 'bureau_create_trip_page.dart';
import 'bureau_trip_detail_page.dart';
import 'services/auth_service.dart' hide JsonMap;
import 'services/bureau_operations_service.dart';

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
      } catch (_) {}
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

  Future<void> _confirmDeleteDraft(JsonMap trip) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Draft Trip?'),
        content: Text(
          'Draft "${trip['title'] ?? 'Paket Trip'}" akan dihapus permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _opsService.deleteDraftTrip(trip['id'].toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draft trip berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      _loadBureauData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _openCreateTrip() async {
    final created = await Navigator.pushNamed(context, '/bureau_create_trip');
    if (created == true) {
      _loadBureauData();
    }
  }

  Future<void> _openEditTrip(JsonMap trip) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BureauCreateTripPage(initialTrip: trip),
      ),
    );
    if (updated == true) {
      _loadBureauData();
    }
  }

  String _formatDestination(dynamic dest) {
    if (dest is Map) {
      return (dest['label'] ?? dest['name'] ?? '-').toString();
    }
    return dest?.toString() ?? '-';
  }

  Color _statusBgColor(String status) {
    switch (status) {
      case 'PUBLISHED':
        return Colors.green.shade50;
      case 'DRAFT':
        return Colors.amber.shade50;
      case 'CLOSED':
        return Colors.blueGrey.shade50;
      case 'CANCELLED':
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'PUBLISHED':
        return Colors.green.shade700;
      case 'DRAFT':
        return Colors.amber.shade800;
      case 'CLOSED':
        return Colors.blueGrey.shade700;
      case 'CANCELLED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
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
                    _buildSummaryGrid(),
                    const SizedBox(height: 20),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'DAFTAR PAKET TRIP',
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
    final activeCount =
        _trips.where((t) => t['status'] == 'PUBLISHED').length;
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Trip Terbit',
            value: '$activeCount',
            icon: Icons.tour_outlined,
            color: primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: 'Total Paket',
            value: '${_trips.length}',
            icon: Icons.inventory_2_outlined,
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
        final status = (trip['status'] ?? 'DRAFT').toString();
        final destText = _formatDestination(trip['destination']);
        final capacity = trip['capacity'] ?? trip['quota'] ?? 0;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BureauTripDetailPage(trip: trip),
              ),
            ).then((_) => _loadBureauData());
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              trip['title'] ?? 'Paket Open Trip',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _statusBgColor(status),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _statusTextColor(status),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$destText • Kuota $capacity org',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                IconButton(
                  tooltip: 'Edit Paket Trip',
                  icon: Icon(Icons.edit_outlined, color: primaryColor, size: 20),
                  onPressed: () => _openEditTrip(trip),
                ),
                if (status == 'DRAFT')
                  IconButton(
                    tooltip: 'Hapus Draft',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () => _confirmDeleteDraft(trip),
                  ),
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