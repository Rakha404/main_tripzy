import 'package:flutter/material.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  final Color primaryColor = const Color(0xFF00647B);
  String activeFilter = 'Semua (4)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: Colors.black54),
            onPressed: () {},
          ),
          Container(
            margin: const EdgeInsets.only(right: 16, left: 8),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: primaryColor,
              child: const Icon(Icons.person, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('Semua (4)'),
                  _buildFilterChip('Transaksi'),
                  _buildFilterChip('Info Trip'),
                  _buildFilterChip('Aktivitas'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Header Pusat Pesan
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'PUSAT PESAN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.checklist_rtl, size: 14, color: primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        'Tandai semua dibaca',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // KELOMPOK HARI INI
            _buildDateHeader('Hari Ini', true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  _buildNotificationCard(
                    icon: Icons.directions_bus_filled_outlined,
                    iconBgColor: const Color(0xFFD6F0FA),
                    iconColor: primaryColor,
                    title: 'Besok Trip Bromo Kamu Berangkat!',
                    description: 'Berkumpul jam 19:30 di Terminal Purabaya. Pastikan bawaan lengkap &...',
                    time: '10 mnt yang lalu',
                    actionText: 'Lihat Tiket & Panduan',
                    actionIcon: Icons.arrow_forward,
                    isUnread: true,
                    cardColor: const Color(0xFFF0F9FD),
                  ),
                  const SizedBox(height: 12),
                  _buildNotificationCard(
                    icon: Icons.business_center_outlined,
                    iconBgColor: const Color(0xFFFFE0B2),
                    iconColor: const Color(0xFFE65100),
                    title: 'Penawaran Baru untuk Request Kamu',
                    description: 'Arek Adventure Malang mengirim penawaran trip kustom Bromo 2H1M...',
                    time: '2 jam yang lalu',
                    actionText: 'Buka Penawaran',
                    actionIcon: Icons.arrow_forward,
                    isUnread: true,
                    cardColor: const Color(0xFFF0F9FD),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // KELOMPOK KEMARIN
            _buildDateHeader('Kemarin', false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildNotificationCard(
                icon: Icons.account_balance_wallet_outlined,
                iconBgColor: const Color(0xFFD6F0FA),
                iconColor: primaryColor,
                title: 'Pembayaran Berhasil',
                description: 'E-voucher Open-Trip Bromo Sunrise 18 Mei 2024 telah terbit. Silakan cek detail...',
                time: 'Kemarin, 14:20',
                actionText: 'Detail E-Voucher',
                actionIcon: Icons.chevron_right,
                isUnread: false,
              ),
            ),
            const SizedBox(height: 24),

            // KELOMPOK PEKAN LALU
            _buildDateHeader('Pekan Lalu', false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  _buildRatingCard(),
                  const SizedBox(height: 12),
                  _buildNotificationCard(
                    icon: Icons.notifications_none_outlined,
                    iconBgColor: const Color(0xFFD6F0FA),
                    iconColor: primaryColor,
                    title: 'Persiapan Trip: H-3 Keberangka...',
                    description: 'Grup koordinasi WhatsApp bersama tour leader telah dibuat. Pastikan nomor...',
                    time: '10 Mei',
                    actionText: 'Buka Link Grup',
                    actionIcon: Icons.open_in_new,
                    isUnread: false,
                    customSubtitle: 'Grup: Bromo Eksplor #4',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Info Box Bawah
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.black54, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 11, color: Colors.black87, height: 1.5),
                          children: [
                            TextSpan(text: 'Menampilkan notifikasi 30 hari terakhir. Pengaturan notifikasi dapat diubah melalui menu '),
                            TextSpan(text: 'Profil & Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
                            TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Komponen Filter Chip
  Widget _buildFilterChip(String label) {
    bool isActive = activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          activeFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black87,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Komponen Tanggal Header (Hari Ini, Kemarin, dll)
  Widget _buildDateHeader(String text, bool hasDot) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (hasDot) ...[
            const SizedBox(width: 6),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),
          ]
        ],
      ),
    );
  }

  // Komponen Kartu Notifikasi Standar
  Widget _buildNotificationCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String description,
    required String time,
    required String actionText,
    required IconData actionIcon,
    required bool isUnread,
    Color cardColor = Colors.white,
    String? customSubtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cardColor == Colors.white ? Colors.grey.shade200 : Colors.transparent,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        margin: const EdgeInsets.only(left: 8, top: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                      ),
                    if (!isUnread)
                      Text(
                        time,
                        style: const TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    customSubtitle != null
                        ? Text(
                            customSubtitle,
                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                          )
                        : isUnread
                            ? Text(
                                time,
                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                              )
                            : const SizedBox(),
                    Row(
                      children: [
                        Text(
                          actionText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(actionIcon, size: 14, color: primaryColor),
                      ],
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

  // Komponen Khusus Kartu Rating
  Widget _buildRatingCard() {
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
              color: Color(0xFFFFE0B2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.star_outline, color: Color(0xFFE65100), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bagaimana trip kamu? Beri rating',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                    ),
                    const Text('12 Mei', style: TextStyle(fontSize: 10, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bantu wisatawan lain dengan membagikan ulasan perjalanan Rafting...',
                  style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                        5,
                        (index) => const Icon(Icons.star_border, color: Color(0xFF8D6E63), size: 18),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1F5FE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Beri Ulasan',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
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
}