import 'package:flutter/material.dart';

import 'components/custom_bottom_nav.dart';
import 'components/chat_bot_fab.dart';
import 'detail_trip.dart';
import 'components/tripzy_app_bar.dart';

class JelajahPage extends StatefulWidget {
  const JelajahPage({super.key});

  @override
  State<JelajahPage> createState() => _JelajahPageState();
}

class _JelajahPageState extends State<JelajahPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFF47B20); // Warna oranye

  // Variabel State untuk mengontrol hasil pencarian "Cocok buat kamu"
  bool _isFiltered = false;
  String _activeFilterCategory = 'Semua';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA), // Warna background yang lembut
      appBar: const TripzyAppBar(
        showBackButton: true,
        showNotificationBadge: true,
      ),
      body: Stack(
        children: [
          // 1. KONTEN UTAMA HALAMAN JELAJAH
          CustomScrollView(
            slivers: [
              // Bagian Header yang tetap di atas saat di-scroll
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderTitle(),
                      _buildSearchBar(context),
                      if (!_isFiltered) _buildCategoryFilters(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bagian Header Hasil Filter (Jika Aktif)
              if (_isFiltered)
                SliverToBoxAdapter(
                  child: Container(
                    color: Colors.white,
                    child: _buildFilteredHeader(),
                  ),
                ),

              // Spasi antara header dan daftar trip
              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Daftar Trip
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildTripCard(
                      imagePath: 'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=600&auto=format&fit=crop',
                      title: 'Bromo Sunrise Midnight & Savana 2H1M',
                      organizer: 'Arek Adventure Malang',
                      rating: 4.9,
                      reviews: 284,
                      price: 'Rp 375.000',
                      departureInfo: _isFiltered
                          ? 'Berangkat: 12 Des 2024 (Pasti Jalan)'
                          : 'Berangkat: Tiap Jumat & Sabtu',
                      remainingSeats: 3,
                      isHighlyRecommended: _isFiltered,
                    ),
                    _buildTripCard(
                      imagePath: 'https://images.unsplash.com/photo-1542360565-df0041dcd792?q=80&w=600&auto=format&fit=crop',
                      title: _isFiltered
                          ? 'Bromo Milky Way & Hunting Sunset 2H1M'
                          : 'Kawah Ijen Blue Fire & Savana Baluran...',
                      organizer: _isFiltered
                          ? 'Bromo Java Tour'
                          : 'Osing Lestari Tour & Travel',
                      rating: 4.8,
                      reviews: _isFiltered ? 119 : 142,
                      price: _isFiltered ? 'Rp 450.000' : 'Rp 520.000',
                      departureInfo: _isFiltered
                          ? 'Berangkat: 13 Des 2024 (Beda 1 hari)'
                          : 'Berangkat: 24 Mei 2024',
                      remainingSeats: _isFiltered ? 4 : 5,
                      isApproaching: _isFiltered,
                    ),
                    _buildTripCard(
                      imagePath: 'https://images.unsplash.com/photo-1626207164414-9988dc824147?q=80&w=600&auto=format&fit=crop',
                      title: _isFiltered
                          ? 'Private/Semi Open-Trip Bromo Eksplor 4 Titik'
                          : 'Nusa Penida 1 Day West Trip & Snorkeling...',
                      organizer: _isFiltered
                          ? 'Malang Overland'
                          : 'Nusantara Dewata Tour',
                      rating: _isFiltered ? 4.9 : 5.0,
                      reviews: _isFiltered ? 82 : 98,
                      price: _isFiltered ? 'Rp 650.000' : 'Rp 460.000',
                      departureInfo: _isFiltered
                          ? 'Berangkat: 12 Des 2024 (Konfirmasi Cepat)'
                          : 'Berangkat: Setiap Hari',
                      remainingSeats: 2,
                      tripType: _isFiltered ? 'SEMI OPEN' : 'OPEN TRIP',
                      isApproaching: _isFiltered,
                    ),
                    if (_isFiltered) _buildCustomRequestBanner(),
                    const SizedBox(
                      height: 100,
                    ), // Spasi bawah agar tidak tertutup FAB
                  ]),
                ),
              ),
            ],
          ),

          // 2. TOMBOL CHATBOT MELAYANG DI POJOK KANAN BAWAH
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

      // 3. IKON LENS MELAYANG DI TENGAH BOTTOM NAV BAR
      floatingActionButton: const CustomLensFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // Bottom Nav Bar (Index 1 untuk Jelajah)
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }

  // --- KOMPONEN APPBAR & HEADER BAWAAN ---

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
            'Temukan 120+ open-trip seru di Jawa & Bali',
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
                      decoration: InputDecoration(
                        hintText: _isFiltered
                            ? 'Gunung Bromo'
                            : 'Cari trip, destinasi, atau biro',
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          color: _isFiltered ? Colors.black87 : Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_isFiltered)
                    GestureDetector(
                      onTap: () {
                        setState(() => _isFiltered = false);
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
          // ICON FILTER (Membuka Bottom Sheet)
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

  Widget _buildCategoryFilters() {
    final categories = ['Semua', 'Termurah', 'Terbaru', 'Terdekat'];
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: SizedBox(
        height: 36,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isActive = _activeFilterCategory == category;
            return GestureDetector(
              onTap: () => setState(() => _activeFilterCategory = category),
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
                  category,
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

  // --- BOTTOM SHEET FILTER (PENGGANTI BANNER HIJAU) ---

  // --- BOTTOM SHEET FILTER (UPDATE KOTA & MULTI-SELECT WISATA) ---

  // --- BOTTOM SHEET FILTER (UPDATE KOTA & WISATA MULTI-SELECT) ---

  void _showFilterBottomSheet(BuildContext context) {
    // State lokal untuk Kota (Multi-select)
    List<String> selectedKota = ['Banyuwangi'];
    final TextEditingController kotaController = TextEditingController();

    // State lokal untuk Tempat Wisata (Multi-select)
    List<String> selectedWisata = [
      'Kawah Ijen Blue Fire',
      'Savana Bekol Baluran',
      'Taman Gandrung Terakota',
    ];
    final TextEditingController wisataController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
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
                            color: primaryColor.withOpacity(0.1),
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
                          'Smart Rekomendasi Trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Isi budget, destinasi, dan waktu luangmu. Kami akan mencarikan open-trip yang paling cocok.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- 1. INPUT KOTA (MULTI-SELECT) ---
                    _buildMultiSelectField(
                      title: 'Kota / Wilayah Tujuan',
                      icon: Icons.location_city_outlined,
                      subtitle: 'Pilih kota yang ingin dituju',
                      hintText: '+ Ketik nama kota lalu klik Tambah...',
                      selectedItems: selectedKota,
                      controller: kotaController,
                      setModalState: setModalState,
                    ),
                    const SizedBox(height: 16),

                    // --- 2. INPUT TEMPAT WISATA (MULTI-SELECT) ---
                    _buildMultiSelectField(
                      title: 'Tempat Wisata Tujuan',
                      icon: Icons.checklist,
                      subtitle: 'Tempat Wisata yang Ingin Dikunjungi',
                      hintText: '+ Ketik nama tempat wisata...',
                      selectedItems: selectedWisata,
                      controller: wisataController,
                      setModalState: setModalState,
                    ),
                    const SizedBox(height: 16),

                    // --- 3. INPUT BUDGET ---
                    _buildFilterInput(
                      label: 'Budget maksimal',
                      prefixText: 'Rp',
                      hint: '500.000',
                    ),
                    const SizedBox(height: 16),

                    // --- 4. INPUT TANGGAL ---
                    _buildFilterInput(
                      label: 'Tanggal berangkat',
                      icon: Icons.calendar_today_outlined,
                      hint: '25 Mei 2024',
                      suffixIcon: Icons.calendar_today,
                    ),
                    const SizedBox(height: 32),

                    // --- TOMBOL ACTION ---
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
                              Navigator.pop(context);
                              setState(() {
                                _isFiltered = true;
                              });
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
      },
    );
  }

  // --- KOMPONEN REUSABLE: MULTI-SELECT KOTA & WISATA ---

  Widget _buildMultiSelectField({
    required String title,
    required IconData icon,
    required String subtitle,
    required String hintText,
    required List<String> selectedItems,
    required TextEditingController controller,
    required StateSetter setModalState,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selectedItems.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selectedItems.map((item) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedItems.remove(item);
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],

              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: controller,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: hintText,
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty) {
                            setModalState(() {
                              selectedItems.add(value.trim());
                              controller.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          setModalState(() {
                            selectedItems.add(controller.text.trim());
                            controller.clear();
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Tambah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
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
      ],
    );
  }

  Widget _buildFilterInput({
    required String label,
    IconData? icon,
    String? prefixText,
    required String hint,
    bool isDropdown = false,
    IconData? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.grey, size: 20),
                const SizedBox(width: 12),
              ],
              if (prefixText != null) ...[
                Text(
                  prefixText,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(color: Colors.black87, fontSize: 14),
                ),
              ),
              if (isDropdown)
                const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              if (suffixIcon != null)
                Icon(suffixIcon, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ],
    );
  }

  // --- HEADER HASIL PENCARIAN (SETELAH FILTER) ---

  Widget _buildFilteredHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Cocok buat kamu (3 trip ditemukan)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isFiltered = false),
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterTag('Gunung Bromo'),
              _buildFilterTag('≤ Rp 500.000'),
              _buildFilterTag('25 Mei 2024'),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFilterTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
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
    );
  }

  // --- KOMPONEN KARTU TRIP ---

  Widget _buildTripCard({
    required String imagePath,
    required String title,
    required String organizer,
    required double rating,
    required int reviews,
    required String price,
    required String departureInfo,
    required int remainingSeats,
    String tripType = 'OPEN TRIP',
    bool isHighlyRecommended = false,
    bool isApproaching = false,
  }) {
    return Container(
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
                child: Image.network(
                  imagePath,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    color: Colors.grey.shade300,
                    child: const Center(
                      child: Icon(Icons.image, color: Colors.grey),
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
                  child: Text(
                    tripType,
                    style: const TextStyle(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isHighlyRecommended)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: Colors.white,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Paling cocok',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isApproaching)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF4F6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: primaryColor,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Mendekati',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const SizedBox(),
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
                        'Sisa $remainingSeats Kursi',
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isHighlyRecommended || isApproaching)
                  const SizedBox(height: 8),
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
                      '$rating',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                          children: _parseDepartureInfo(departureInfo),
                        ),
                      ),
                    ),
                  ],
                ),
                if (isHighlyRecommended)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF4F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: primaryColor, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Sesuai budget & tanggalmu',
                          style: TextStyle(
                            fontSize: 11,
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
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
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetailTripPage(),
                          ),
                        );
                      },
                      child: Container(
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

  // --- KOMPONEN BANNER ORANYE (REQUEST TRIP CUSTOM) ---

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

  List<TextSpan> _parseDepartureInfo(String info) {
    if (info.contains('(')) {
      final parts = info.split('(');
      return [
        TextSpan(text: '${parts[0]}('),
        TextSpan(
          text: parts[1].replaceAll(')', ''),
          style: TextStyle(
            color: parts[1].contains('Beda') ? accentColor : Colors.black87,
            fontStyle: FontStyle.italic,
          ),
        ),
        const TextSpan(text: ')'),
      ];
    }
    return [TextSpan(text: info)];
  }
}
