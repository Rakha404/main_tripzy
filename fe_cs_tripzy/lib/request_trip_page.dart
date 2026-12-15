import 'package:flutter/material.dart';

import 'send_request.dart';

// Sesuaikan path import ini dengan lokasi file komponenmu
import 'components/tripzy_components.dart';

class RequestTripPage extends StatefulWidget {
  const RequestTripPage({super.key});

  @override
  State<RequestTripPage> createState() => _RequestTripPageState();
}

class _RequestTripPageState extends State<RequestTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color bgColor = const Color(0xFFF8F9FA);
  DateTime? _selectedDate;
  int _participantCount = 10;
  final List<String> _selectedDestinations = [
    'Kawah Ijen Blue Fire',
    'Savana Bekol Baluran',
    'Taman Gandrung Terakota',
  ];

  // Fungsi Kalender (tetap di sini karena berhubungan dengan State lokal)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeroHeader(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildDestinasiDanTanggalCard(),
                  const SizedBox(height: 16),
                  _buildRombonganCard(),
                  const SizedBox(height: 16),
                  _buildKendaraanCard(),
                  const SizedBox(height: 16),
                  _buildTempatWisataCard(),
                  const SizedBox(height: 16),
                  _buildTransparansiBanner(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  // --- KOMPONEN HALAMAN UTAMA ---

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Request Trip Kustom',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F6F4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFB2DFDB)),
            ),
            child: const Text(
              'Maks. 3 Request OPEN',
              style: TextStyle(
                color: Color(0xFF00796B),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Rancang Trip Impianmu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Biro wisata terverifikasi di Jawa & Bali akan bersaing mengirimkan penawaran harga & armada terbaik khusus rombonganmu dalam 24 jam.',
            style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepItem('1', 'Isi\nKebutuhan', true),
              const Icon(Icons.arrow_forward, color: Colors.white54, size: 16),
              _buildStepItem('2', 'Terima\nPenawaran', false),
              const Icon(Icons.arrow_forward, color: Colors.white54, size: 16),
              _buildStepItem('3', 'Pilih &\nGass', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(String number, String text, bool isActive) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.white.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? primaryColor : Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? Colors.white : Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildDestinasiDanTanggalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      // MENGGUNAKAN KOMPONEN DARI TRIP_COMPONENTS
      decoration: TripComponents.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripComponents.buildCardHeader(
            Icons.explore_outlined,
            'Destinasi & Tanggal',
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TripComponents.buildRequiredLabel('Destinasi Tujuan'),
              const Text(
                'Wilayah Jawa & Bali',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TripComponents.buildMockInput(
            icon: Icons.location_on_outlined,
            text: 'Kawah Ijen (Jawa Timur)',
            isDropdown: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Inspirasi: ',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    TripComponents.buildMiniChip('Gunung Bromo'),
                    TripComponents.buildMiniChip('Kawah Ijen'),
                    TripComponents.buildMiniChip('Nusa Penida Bali'),
                    TripComponents.buildMiniChip('Dieng'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TripComponents.buildRequiredLabel('Tanggal Mulai Perjalanan'),
          const SizedBox(height: 8),
          TripComponents.buildMockInput(
            icon: Icons.calendar_today_outlined,
            text: _selectedDate == null
                ? 'Pilih Tanggal'
                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
            onTap: () => _selectDate(context),
          ),
          const SizedBox(height: 16),
          TripComponents.buildRequiredLabel('Durasi Perjalanan (Hari)'),
          const SizedBox(height: 8),
          TripComponents.buildMockInput(
            icon: Icons.access_time,
            text: '3 Hari (3D2N)',
            isDropdown: true,
          ),
          const SizedBox(height: 16),
          _buildAlertBox(),
        ],
      ),
    );
  }

  Widget _buildAlertBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.amber.shade900,
                  height: 1.4,
                ),
                children: const [
                  TextSpan(text: 'Batas penawaran lelang ('),
                  TextSpan(
                    text: 'expires_at',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(text: ') dihitung otomatis oleh sistem Tripzy.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRombonganCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: TripComponents.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripComponents.buildCardHeader(
            Icons.people_alt_outlined,
            'Total Rombongan',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jumlah Peserta',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Rombongan Keluarga /\nKantor',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (_participantCount > 1)
                          setState(() => _participantCount--);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Icon(
                          Icons.remove,
                          size: 20,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    RichText(
                      text: TextSpan(
                        text: '$_participantCount ',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Org',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => setState(() => _participantCount++),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 20,
                          color: Colors.white,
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

  Widget _buildKendaraanCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: TripComponents.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TripComponents.buildCardHeader(
                Icons.directions_bus_filled_outlined,
                'Preferensi Kendaraan',
              ),
              TripComponents.buildBadgeOpsional(),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Preferensi Tipe Kendaraan (Opsional)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TripComponents.buildMockInput(
            icon: Icons.directions_bus_outlined,
            text: 'Bebas / Terserah Biro',
            isDropdown: true,
          ),
          const SizedBox(height: 8),
          const Text(
            'Biro akan menyesuaikan armada lelang sesuai preferensi kapasitas & kenyamanan kursi ini.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTempatWisataCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: TripComponents.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TripComponents.buildCardHeader(
                Icons.checklist,
                'Tempat Wisata Tujuan',
              ),
              TripComponents.buildBadgeOpsional(),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Tempat Wisata yang Ingin Dikunjungi (Opsional)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedDestinations.map((dest) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dest,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '+ Ketik nama tempat wisata lalu teka...',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(6),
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
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Boleh diisi lebih dari 1 tempat atau dikosongkan agar Biro yang menyarankan rute tempat wisatanya.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          const Text(
            'Catatan Tambahan untuk Biro (Opsional)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Text(
              'Mohon penginapan bersih dan driver ramah ramah anak, titik jemput dekat pusat kota.',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransparansiBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD8F7F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: Color(0xFF00796B),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jaminan Transparansi Tripzy',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF004D40),
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF00695C),
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text:
                            'Setelah diajukan, bandingkan tawaran biro di tab ',
                      ),
                      TextSpan(
                        text: 'Request Saya',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: '. Anda dapat '),
                      TextSpan(
                        text: 'Bayar di Aplikasi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: ' (tiket garansi terbit)'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              SendRequestSuccessSheet.show(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Kirim Request Trip',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
