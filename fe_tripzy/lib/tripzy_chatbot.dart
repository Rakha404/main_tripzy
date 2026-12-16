import 'package:flutter/material.dart';

class TripzyChatbotPage extends StatefulWidget {
  const TripzyChatbotPage({super.key});

  @override
  State<TripzyChatbotPage> createState() => _TripzyChatbotPageState();
}

class _TripzyChatbotPageState extends State<TripzyChatbotPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final TextEditingController _messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // Tag Tanggal
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Hari Ini',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Pesan Selamat Datang dari Bot
                _buildBotBubble(
                  content: const Text(
                    'Halo! Saya Asisten Tripzy. Mau cari trip seru di Jawa atau Bali, cek prakiraan cuaca, atau butuh bantuan pesan tiket? Silakan tanya apa saja ya!',
                    style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                  ),
                  time: '10:14',
                ),
                const SizedBox(height: 16),

                // 2. Pesan User 1
                _buildUserBubble(
                  text: 'Cari trip pegunungan di bawah 1 juta bulan Desember',
                  time: '10:15',
                ),
                const SizedBox(height: 16),

                // 3. Respon Bot 1: Rekomendasi Trip
                _buildBotBubble(
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tentu! Ada 2 rekomendasi open-trip pegunungan populer dengan bujet di bawah Rp 1.000.000 untuk bulan Desember:',
                        style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      _buildTripCard(
                        imageUrl: 'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=200&auto=format&fit=crop',
                        title: 'Bromo Midnight & Sun...',
                        rating: '4.9 (420)',
                        price: 'Rp 350.000',
                      ),
                      const SizedBox(height: 10),
                      _buildTripCard(
                        imageUrl: 'https://indonesiakaya.com/wp-content/uploads/2020/10/kawah-ijen-5.jpg',
                        title: 'Kawah Ijen Blue Fire 2...',
                        rating: '4.8 (195)',
                        price: 'Rp 750.000',
                      ),
                    ],
                  ),
                  time: '10:15',
                ),
                const SizedBox(height: 16),

                // 4. Pesan User 2
                _buildUserBubble(
                  text: 'Cuaca Bromo minggu depan gimana?',
                  time: '10:16',
                ),
                const SizedBox(height: 16),

                // 5. Respon Bot 2: Widget Prakiraan Cuaca
                _buildBotBubble(
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prakiraan cuaca kawasan Taman Nasional Bromo Tengger Semeru minggu depan (15–21 Des):',
                        style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      _buildWeatherCard(),
                    ],
                  ),
                  time: '10:16',
                ),
                const SizedBox(height: 16),

                // 6. Indikator Bot Mengetik (Typing Dot Indicator)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: primaryColor,
                      child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          _buildDot(),
                          const SizedBox(width: 4),
                          _buildDot(),
                          const SizedBox(width: 4),
                          _buildDot(),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Bottom Bar: Chips Rekomendasi Pertanyaan & Input Box
          _buildBottomInputSection(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: primaryColor,
            child: const Icon(Icons.chat_outlined, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Asisten Tripzy',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                Text(
                  'Tanya trip, cuaca, atau cara bo...',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.black87),
          onPressed: () {},
        ),
        Container(
          margin: const EdgeInsets.only(right: 12),
          child: CircleAvatar(
            radius: 14,
            backgroundColor: primaryColor,
            child: const Icon(Icons.person, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildBotBubble({required Widget content, required String time}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: primaryColor,
          child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: content,
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        const SizedBox(width: 32),
      ],
    );
  }

  Widget _buildUserBubble({required String text, required String time}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 40),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.white, height: 1.3),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$time • Dibaca ',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
            Icon(Icons.done_all, size: 12, color: primaryColor),
          ],
        ),
      ],
    );
  }

  Widget _buildTripCard({
    required String imageUrl,
    required String title,
    required String rating,
    required String price,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF5FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              imageUrl,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(width: 70, height: 70, color: Colors.grey.shade300),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                      child: Text('Open Trip', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: primaryColor)),
                    ),
                    const SizedBox(width: 4),
                    const Text('• Jadwal Des 2026', style: TextStyle(fontSize: 9, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.star, size: 11, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(rating, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(price, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryColor)),
                    const Text('/org', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/detail_trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Lihat', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF5FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.black87),
                  const SizedBox(width: 4),
                  const Text('Gunung Bromo ...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFFC7E6F8), borderRadius: BorderRadius.circular(8)),
                child: const Text('Cerah Berawan', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('11°C – 18°C', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 2),
                  const Text('Suhu Dini Hari: 7°C - Dingin!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFC04C1C))),
                ],
              ),
              const Icon(Icons.wb_cloudy_outlined, size: 36, color: Color(0xFF0284C7)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              const Text('Peluang Hujan: ', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Text('20% (Rendah)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.air, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              const Text('Angin: ', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Text('12 km/jam • ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
              const Text('Visibilitas: ', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Text('Sangat Baik', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDD5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 14, color: Color(0xFFC04C1C)),
                const SizedBox(width: 6),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 10, color: Colors.black87, height: 1.3),
                      children: [
                        TextSpan(text: 'Tips: ', style: TextStyle(fontWeight: FontWeight.bold)),
                        TextSpan(
                          text: 'Siapkan jaket tebal windproof, sarung tangan, & kupluk. Suhu menjelang sunrise bisa mencapai 5–7°C.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDot() {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.grey,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildBottomInputSection() {
    return Container(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Column(
        children: [
          // Chips Pertanyaan Cepat
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _buildQuickChip('Cari trip murah'),
                const SizedBox(width: 8),
                _buildQuickChip('Cek cuaca'),
                const SizedBox(width: 8),
                _buildQuickChip('Cara booking'),
                const SizedBox(width: 8),
                _buildQuickChip('Cara bayar'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Input Bar & Tombol Kirim
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.add_circle_outline, color: Colors.grey.shade600),
                  onPressed: () {},
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF5FA),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Tulis pesan...',
                        hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    onPressed: () {},
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildQuickChip(String label) {
    return OutlinedButton(
      onPressed: () {
        _messageController.text = label;
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: Colors.grey.shade300),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }
}