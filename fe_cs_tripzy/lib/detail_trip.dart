import 'package:flutter/material.dart';

class DetailTripPage extends StatefulWidget {
  const DetailTripPage({super.key});

  @override
  State<DetailTripPage> createState() => _DetailTripPageState();
}

class _DetailTripPageState extends State<DetailTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFF47B20); // Oranye
  final Color bgLight = const Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTags(),
                  const SizedBox(height: 12),
                  _buildTitleSection(),
                  const SizedBox(height: 16),
                  _buildOrganizerCard(),
                  const SizedBox(height: 16),
                  _buildGridInfo(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Deskripsi'),
                  _buildDescription(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Rundown Perjalanan'),
                  _buildRundown(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Benefit yang Didapat'),
                  _buildBenefits(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Titik Penjemputan'),
                  _buildPickupPoints(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Kendaraan Perjalanan'),
                  _buildTransport(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Penginapan Transit'),
                  _buildAccommodation(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Prediksi Cuaca Bromo'),
                  _buildWeather(),
                  const SizedBox(height: 24),
                  _buildReviews(),
                  const SizedBox(height: 40), // Spasi bawah sebelum bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250.0,
      pinned: true,
      backgroundColor: primaryColor,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: primaryColor,
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://indonesiajuara.asia/wp-content/uploads/2025/07/Bukit-Kingkong-Bromo-Bromo-Tour-IndonesiaJuara-Trip_11zon_11zon.webp',
              fit: BoxFit.cover,
            ),
            // Indikator halaman (dots)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDot(true),
                  _buildDot(false),
                  _buildDot(false),
                  _buildDot(false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: isActive ? 12 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildTags() {
    return Row(
      children: [
        _buildTagChip('Pegunungan'),
        const SizedBox(width: 8),
        _buildTagChip('Alam Bebas'),
      ],
    );
  }

  Widget _buildTagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bromo Sunrise 2D1N',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 16),
            const SizedBox(width: 4),
            const Text(
              '4.9',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const Text(
              ' • (283 ulasan)',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.location_on_outlined,
              color: Colors.grey,
              size: 14,
            ),
            const SizedBox(width: 4),
            const Text(
              'Gunung Bromo (Jawa Timur)',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrganizerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: primaryColor,
            radius: 20,
            child: const Text(
              'AA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Arek Adventure...',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified, color: Colors.green, size: 10),
                          SizedBox(width: 2),
                          Text(
                            'Legal',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 12),
                    SizedBox(width: 4),
                    Text(
                      '4.9 (284 ulasan)',
                      style: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Lihat Profil',
              style: TextStyle(
                color: primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridInfo() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGridItem(
                Icons.calendar_today_outlined,
                'TANGGAL BERANGKAT - PULANG',
                '12 - 13 Des 2024',
                'Durasi 2D1N',
                primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGridItem(
                Icons.access_time,
                'JAM BERANGKAT',
                '19:30 WIB',
                'Kumpul 19:00 WIB',
                primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildGridItem(
                Icons.person_outline,
                'SISA KUOTA',
                'Sisa 4 kursi',
                'Dari 32 peserta',
                accentColor,
                true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGridItem(
                Icons.hourglass_bottom,
                'BATAS PENDAFTARAN',
                '10 Des 2024',
                'Pukul 23:59 WIB',
                Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem(
    IconData icon,
    String title,
    String value,
    String subtitle,
    Color color, [
    bool isBadge = false,
  ]) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 18),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          isBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jelajahi keindahan sunrise legendaris Gunung Bromo, lautan pasir berbisik, kawah aktif, dan bukit teletubbies savana hijau dalam paket open...',
            style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Baca Selengkapnya',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRundown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jadwal tentatif open trip 2D1N',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        // Placeholder untuk gambar bagan rundown (seperti di desain)
        Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'Ketuk untuk perbesar',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Timeline List
        _buildTimelineItem(
          '1',
          'Hari 1 • Penjemputan & Transit',
          '19:00 - 23:00 WIB: Penjemputan di meeting point Surabaya & Malang, perjalanan malam menuju Tosari rest lodge.',
          true,
        ),
        _buildTimelineItem(
          '2',
          'Hari 2 • Eksplorasi Bromo & Pulang',
          '03:00 - 15:00 WIB: Sunrise Bukit Penanjakan, Kawah Bromo, Pasir Berbisik, Savana Teletubbies, kembali ke meeting point asal.',
          false,
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    String number,
    String title,
    String desc,
    bool isLast,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: primaryColor,
              child: Text(
                number,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            if (isLast)
              Container(
                width: 2,
                height: 50,
                color: Colors.grey.shade300,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBenefits() {
    final benefits = [
      'Tiket masuk resmi TNBTS (Wisatawan Domestik)',
      'Jeep Bromo 4x4 kapasitas maks 6 orang',
      'Makan 3x (1x makan malam, 1x sarapan, 1x makan siang)',
      'Air mineral 600ml & masker penutup debu pasir',
      'Tour leader ramah & pemandu lokal bersertifikasi',
      'Dokumentasi foto (kamera mirrorless & file Google Drive)',
      'P3K standar & asuransi perjalanan wisata',
    ];

    return Column(
      children: benefits.map((b) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  b,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPickupPoints() {
    return Column(
      children: [
        _buildPickupCard(
          Icons.directions_bus_outlined,
          'Terminal Purabaya (Bungurasih)',
          'Area Parkir Depan Indomaret Point',
          'Pukul 19:30 WIB',
        ),
        const SizedBox(height: 12),
        _buildPickupCard(
          Icons.train_outlined,
          'Stasiun Malang Kota Baru',
          'Pintu Timur (Depan Monumen Juang)',
          'Pukul 21:00 WIB',
        ),
        const SizedBox(height: 12),
        _buildPickupCard(
          Icons.local_parking_outlined,
          'Rest Area Karanglo Singosari',
          'Dekat Gerbang Tol Malang',
          'Pukul 21:45 WIB',
        ),
      ],
    );
  }

  Widget _buildPickupCard(
    IconData icon,
    String title,
    String subtitle,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFEBF4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  'Peta',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.open_in_new, color: primaryColor, size: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransport() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=600&auto=format&fit=crop', // Gambar bus
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bus Besar + Legrest',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Format 2-2',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Kapasitas 32 Penumpang • AC Dingin • Port USB Charger\n• Selimut & Bantal Bersih',
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, color: primaryColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Tanya Ketersediaan Kursi',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccommodation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1590490360182-c33d57733427?q=80&w=600&auto=format&fit=crop', // Gambar kamar
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bromo Sunrise Lodge / Homestay Tosari',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            'Kamar transit istirahat & bersih-bersih sebelum naik jeep 4x4, water heater (air hangat), sajian teh & kopi hangat, WIFI gratis.',
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildWeather() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildWeatherCard(
                '12 Des (H-0)',
                Icons.wb_sunny_outlined,
                '14° - 21°C',
                'Hujan: 15%',
                Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildWeatherCard(
                '13 Des (Sunrise)',
                Icons.ac_unit,
                '6° - 16°C',
                'Cerah Berawan (10%)',
                const Color(0xFFEBF4F6),
                true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildWeatherCard(
                '14 Des',
                Icons.cloud_outlined,
                '13° - 20°C',
                'Hujan: 25%',
                Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEBF4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: primaryColor, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Saran: Suhu dini hari di Penanjakan bisa mencapai 6°C. Wajib membawa jaket tebal/windbreaker, kupluk rajut, sarung tangan, serta jas hujan cadangan.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherCard(
    String date,
    IconData icon,
    String temp,
    String status,
    Color bgColor, [
    bool isHighlight = false,
  ]) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlight
              ? primaryColor.withOpacity(0.3)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Text(
            date,
            style: TextStyle(
              fontSize: 10,
              color: isHighlight ? primaryColor : Colors.grey,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 8),
          Icon(
            icon,
            color: isHighlight ? primaryColor : Colors.amber,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            temp,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 9,
              color: isHighlight ? primaryColor : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReviews() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Text(
                  'Ulasan ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Icon(Icons.star, color: Colors.black87, size: 14),
                Text(
                  ' 4.9 (283)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Text(
              'Lihat semua (283) >',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildReviewItem(
          'DP',
          'Dinda Pratiwi',
          'Trip 20 Nov 2024',
          'Seru banget! Tour leader Mas Danang komunikatif, jeepnya nyaman, dan spot fotonya dapet angle terbaik tanpa desak-desakan.',
        ),
        const SizedBox(height: 12),
        _buildReviewItem(
          'BS',
          'Budi Santoso',
          'Trip 15 Nov 2024',
          'Pertama kali solo trip ikut open-trip Tripzy. Rombongannya asik dan tepat waktu. Fasilitas sesuai yang dijanjikan.',
        ),
      ],
    );
  }

  Widget _buildReviewItem(
    String initials,
    String name,
    String date,
    String comment,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFEBF4F6),
                radius: 16,
                child: Text(
                  initials,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) =>
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"$comment"',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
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
                        text: 'Rp 450.000',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const TextSpan(
                        text: ' /org',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/booking_trip');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Booking',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
