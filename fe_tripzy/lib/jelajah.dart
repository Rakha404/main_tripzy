import 'package:flutter/material.dart';

import 'components/custom_bottom_nav.dart';
import 'components/chat_bot_fab.dart';
import 'components/tripzy_app_bar.dart';
import 'detail_trip.dart';
import 'services/trip_service.dart';

class JelajahPage extends StatefulWidget {
  const JelajahPage({super.key});

  @override
  State<JelajahPage> createState() => _JelajahPageState();
}

class _JelajahPageState extends State<JelajahPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFF47B20);

  final TripService _tripService = TripService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedSort = 'NEWEST';
  String? _filterProvince;
  num? _filterMaxPrice;
  String? _filterDateFrom;

  bool _isLoading = true;
  String? _error;
  int _totalTrips = 0;
  List<Map<String, dynamic>> _trips = [];
  Map<String, String> _authHeaders = {};

  bool get _hasActiveFilter =>
      (_filterProvince != null && _filterProvince!.isNotEmpty) ||
      _filterMaxPrice != null ||
      (_filterDateFrom != null && _filterDateFrom!.isNotEmpty) ||
      _searchController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final headers = await _tripService.getAuthHeaders();
    if (mounted) setState(() => _authHeaders = headers);
    await _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final res = await _tripService.getTrips(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        province: _filterProvince,
        maxPrice: _filterMaxPrice,
        dateFrom: _filterDateFrom,
        sort: _selectedSort,
        page: 1,
        limit: 20,
      );

      final rawItems = res['items'] ?? res['data'] ?? [];
      final items = (rawItems is List ? rawItems : [])
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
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
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filterProvince = null;
      _filterMaxPrice = null;
      _filterDateFrom = null;
      _selectedSort = 'NEWEST';
    });
    _loadTrips();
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

  String _formatDate(dynamic raw) {
    if (raw == null) return '-';
    final str = raw.toString();
    if (str.isEmpty) return '-';
    final dt = DateTime.tryParse(str);
    if (dt == null) return str.split('T').first;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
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
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: const TripzyAppBar(
        showBackButton: true,
        showNotificationBadge: true,
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _initData,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderTitle(),
                        _buildSearchBar(context),
                        _buildSortFilters(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (_hasActiveFilter)
                  SliverToBoxAdapter(
                    child: Container(
                      color: Colors.white,
                      child: _buildFilteredHeader(),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                _buildTripListSliver(),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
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
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }

  Widget _buildTripListSliver() {
    if (_isLoading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Colors.red),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _loadTrips,
                  icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_trips.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 32),
              Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              const Text(
                'Belum ada open trip yang cocok dengan pencarianmu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              _buildCustomRequestBanner(),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index == _trips.length) {
              return _buildCustomRequestBanner();
            }
            final trip = _trips[index];
            final tripId = trip['id']?.toString() ?? '';
            final title = trip['title']?.toString() ?? 'Paket Open Trip';
            final bureau = trip['bureau'];
            final organizer = bureau is Map
                ? (bureau['name']?.toString() ?? 'Biro Mitra')
                : (trip['bureauName']?.toString() ?? 'Biro Mitra');
            final rating = trip['rating']?.toString() ?? 'Baru';
            final reviews = trip['reviewCount'] ?? trip['reviewsCount'] ?? 0;
            final price = _formatRupiah(trip['price']);
            final departDate = _formatDate(
              trip['departureDate'] ?? trip['startDate'],
            );
            final seats = trip['remainingSeats'] ??
                trip['availableSeats'] ??
                trip['capacity'];
            final imageUrl = _resolveTripImageUrl(trip);

            return _buildTripCard(
              tripId: tripId,
              imageUrl: imageUrl,
              title: title,
              organizer: organizer,
              rating: rating,
              reviews: reviews is num ? reviews.toInt() : 0,
              price: price,
              departureInfo: 'Berangkat: $departDate',
              remainingSeats: seats is num ? seats.toInt() : null,
            );
          },
          childCount: _trips.length + (_hasActiveFilter ? 1 : 0),
        ),
      ),
    );
  }

  Widget _buildHeaderTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jelajah',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Temukan $_totalTrips open-trip seru di Jawa & Bali',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _loadTrips(),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Cari trip, destinasi, atau biro',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _loadTrips();
                      },
                      child: const Icon(
                        Icons.cancel_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              icon: Icon(Icons.tune, color: primaryColor, size: 20),
              onPressed: () => _showFilterBottomSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortFilters() {
    final options = [
      {'label': 'Terbaru', 'value': 'NEWEST'},
      {'label': 'Termurah', 'value': 'CHEAPEST'},
      {'label': 'Terlama', 'value': 'OLDEST'},
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: SizedBox(
        height: 36,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: options.length,
          itemBuilder: (context, index) {
            final opt = options[index];
            final isActive = _selectedSort == opt['value'];
            return GestureDetector(
              onTap: () {
                if (_selectedSort == opt['value']) return;
                setState(() => _selectedSort = opt['value']!);
                _loadTrips();
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive ? primaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isActive ? primaryColor : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  opt['label']!,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.black87,
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final provinceController = TextEditingController(text: _filterProvince ?? '');
    final maxPriceController = TextEditingController(
      text: _filterMaxPrice?.toString() ?? '',
    );
    final dateController = TextEditingController(text: _filterDateFrom ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.auto_awesome,
                        color: primaryColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Filter Pencarian Trip',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Provinsi Tujuan',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: provinceController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Jawa Timur, Bali',
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Budget Maksimal (Rp)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Contoh: 500000',
                    prefixText: 'Rp ',
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Berangkat Mulai Tanggal (YYYY-MM-DD)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                    );
                    if (picked != null) {
                      final m = picked.month.toString().padLeft(2, '0');
                      final d = picked.day.toString().padLeft(2, '0');
                      dateController.text = '${picked.year}-$m-$d';
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Pilih tanggal berangkat',
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final prov = provinceController.text.trim();
                          final priceRaw = maxPriceController.text
                              .replaceAll(RegExp(r'[^0-9]'), '');
                          final dateRaw = dateController.text.trim();
                          Navigator.pop(context);
                          setState(() {
                            _filterProvince = prov.isEmpty ? null : prov;
                            _filterMaxPrice = priceRaw.isEmpty
                                ? null
                                : num.tryParse(priceRaw);
                            _filterDateFrom = dateRaw.isEmpty ? null : dateRaw;
                          });
                          _loadTrips();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text(
                          'Terapkan & Cari',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilteredHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hasil pencarian ($_totalTrips trip ditemukan)',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: _resetFilters,
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_searchController.text.trim().isNotEmpty)
                _buildFilterTag(_searchController.text.trim(), () {
                  _searchController.clear();
                  _loadTrips();
                }),
              if (_filterProvince != null)
                _buildFilterTag(_filterProvince!, () {
                  setState(() => _filterProvince = null);
                  _loadTrips();
                }),
              if (_filterMaxPrice != null)
                _buildFilterTag('≤ ${_formatRupiah(_filterMaxPrice)}', () {
                  setState(() => _filterMaxPrice = null);
                  _loadTrips();
                }),
              if (_filterDateFrom != null)
                _buildFilterTag('Mulai $_filterDateFrom', () {
                  setState(() => _filterDateFrom = null);
                  _loadTrips();
                }),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFilterTag(String label, VoidCallback onRemove) {
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.close, size: 14, color: primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard({
    required String tripId,
    required String? imageUrl,
    required String title,
    required String organizer,
    required String rating,
    required int reviews,
    required String price,
    required String departureInfo,
    required int? remainingSeats,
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
        margin: const EdgeInsets.only(bottom: 16),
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
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 160,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.landscape_outlined,
                                color: Colors.grey,
                                size: 40,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          height: 160,
                          width: double.infinity,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Icon(
                              Icons.landscape_outlined,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'OPEN TRIP',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          remainingSeats != null
                              ? 'Sisa $remainingSeats Kursi'
                              : 'Tersedia',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' ($reviews ulasan)',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          organizer,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        departureInfo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mulai dari',
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(color: Colors.black87),
                              children: [
                                TextSpan(
                                  text: price,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' /org',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Detail',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: Colors.black87,
                            ),
                          ],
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

  Widget _buildCustomRequestBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.tune, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum nemu jadwal yang pas?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Buat Request Trip kustom dan biro terverifikasi kami akan memberikan penawaran terbaik sesuai tanggalmu.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/request_trip_page');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Kirim Request Trip',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}