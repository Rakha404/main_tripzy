import 'package:flutter/material.dart';

import 'components/custom_bottom_nav.dart';
import 'components/chat_bot_fab.dart';
import 'edit_profile.dart';
import 'change_password.dart';
import 'customer_service.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final Color primaryColor = const Color(0xFF00647B); // Teal khas Tripzy
  final Color accentColor = const Color(0xFFFF6B00); // Oranye khas Tripzy
  final Color bgColor = const Color(0xFFF5F8FA); // Background abu muda
  final Color iconBgColor = const Color(0xFFEBF5FA); // Background icon menu

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // Card Header User Info
                _buildHeaderUserInfo(),

                const SizedBox(height: 20),

                // SEKSI 1: AKUN
                _buildSectionTitle('AKUN'),
                _buildMenuContainer([
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    title: 'Lihat & Ubah Profil',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditProfilePage(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.lock_outline,
                    title: 'Ubah Kata Sandi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChangePasswordPage(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.notifications_none,
                    title: 'Notifikasi',
                    badge: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    onTap: () => Navigator.pushNamed(context, '/notifikasi'),
                  ),
                ]),

                const SizedBox(height: 20),

                // SEKSI 2: AKTIVITAS
                _buildSectionTitle('AKTIVITAS'),
                _buildMenuContainer([
                  _buildMenuItem(
                    icon: Icons.star_border,
                    title: 'Rating & Ulasan Saya',
                    badge: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '4 Ulasan',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    onTap: () {},
                  ),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.explore_outlined,
                    title: 'Request Trip Saya',
                    badge: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBAE6FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '1 Aktif',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0369A1),
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pushNamed(context, '/my_trip'),
                  ),
                ]),

                const SizedBox(height: 20),

                // SEKSI 3: BANTUAN
                _buildSectionTitle('BANTUAN'),
                _buildMenuContainer([
_buildMenuItem(
  icon: Icons.support_agent_outlined,
  title: 'Layanan / Customer Service',
  subtitle: 'WhatsApp & Live Chat 24 Jam',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CustomerServicePage(),
      ),
    );
  },
),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.article_outlined,
                    title: 'Syarat & Ketentuan',
                    onTap: () {},
                  ),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.shield_outlined,
                    title: 'Kebijakan Privasi',
                    onTap: () {},
                  ),
                ]),

                const SizedBox(height: 20),

                // SEKSI 4: LAINNYA
                _buildSectionTitle('LAINNYA'),
                _buildMenuContainer([
                  _buildMenuItem(
                    icon: Icons.logout,
                    title: 'Keluar',
                    onTap: () {},
                  ),
                  _buildDivider(),
                  _buildMenuItem(
                    icon: Icons.delete_outline,
                    title: 'Hapus Akun',
                    titleColor: Colors.red,
                    iconBgColorOverride: const Color(0xFFFEE2E2),
                    iconColorOverride: Colors.red,
                    onTap: () {},
                  ),
                ]),

                const SizedBox(height: 28),

                // App Version & Copyright Footer
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: iconBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.travel_explore,
                          size: 18,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tripzy v2.4.1 (Build 202612)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Dibuat untuk Wisatawan Jawa & Bali • Aman & Terpercaya',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // CHATBOT FAB (Tombol melayang)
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
      bottomNavigationBar: const CustomBottomNav(currentIndex: 4),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildHeaderUserInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Foto Profil & Tombol Kamera
          Stack(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(
                  'https://i.pravatar.cc/150?img=32',
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Nama & Badge Terverifikasi
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Rina Putri',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified, size: 10, color: primaryColor),
                    const SizedBox(width: 2),
                    Text(
                      'Terverifikasi',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Email & No Telp
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.mail_outline, size: 12, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                'rina.putri@email.com',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.phone_outlined, size: 12, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                '0812-9876-5432',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tombol Lihat & Ubah Profil
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
              },
              icon: Icon(
                Icons.edit_note_outlined,
                size: 18,
                color: primaryColor,
              ),
              label: Text(
                'Lihat & Ubah Profil',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEBF5FA),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildMenuContainer(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? badge,
    Color? titleColor,
    Color? iconBgColorOverride,
    Color? iconColorOverride,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBgColorOverride ?? iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: iconColorOverride ?? primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
            if (badge != null) ...[badge, const SizedBox(width: 8)],
            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 14,
      endIndent: 14,
      color: Colors.grey.shade100,
    );
  }
}
