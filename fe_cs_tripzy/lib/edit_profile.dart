import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final Color primaryColor = const Color(0xFF00647B); // Teal khas Tripzy
  final Color bgColor = const Color(0xFFF5F8FA);      // Background abu-abu muda
  final Color inputBgColor = const Color(0xFFEBF5FA); // Background input biru muda

  // Controller untuk Form Input
  final TextEditingController _namaController =
      TextEditingController(text: 'Rina Putri');
  final TextEditingController _phoneController =
      TextEditingController(text: '812-9876-5432');
  final TextEditingController _emailController =
      TextEditingController(text: 'rina.putri@email.com');
  final TextEditingController _kotaController =
      TextEditingController(text: 'Surabaya');

  @override
  void dispose() {
    _namaController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _kotaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ubah Profil',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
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
          children: [
            const SizedBox(height: 24),

            // Foto Profil & Ubah Foto Header
            _buildAvatarSection(),

            const SizedBox(height: 24),

            // Card Form Input Utama
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildFormCard(),
            ),

            const SizedBox(height: 16),

            // Banner Info Data Terlindungi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildProtectedDataBanner(),
            ),

            const SizedBox(height: 24),

            // Tombol Simpan Perubahan & Footer Note
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Tampilkan notifikasi simpan berhasil
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Perubahan profil berhasil disimpan!'),
                            backgroundColor: Color(0xFF00647B),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.save_outlined, color: Colors.white, size: 20),
                      label: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Perubahan akan otomatis diperbarui di seluruh tiket dan\npesanan aktifmu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildAvatarSection() {
    return Column(
      children: [
        Stack(
          children: [
            const CircleAvatar(
              radius: 46,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=32'),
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
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Ubah Foto Profil',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Format JPG atau PNG, maks 5MB',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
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
          // 1. Nama Lengkap
          _buildFieldHeader('Nama Lengkap', isRequired: true),
          const SizedBox(height: 6),
          _buildInputContainer(
            prefixIcon: Icons.badge_outlined,
            controller: _namaController,
          ),
          const SizedBox(height: 6),
          _buildFieldHelper(
            icon: Icons.info_outline,
            text: 'Gunakan nama sesuai KTP untuk keperluan asuransi trip',
          ),
          const SizedBox(height: 16),

          // 2. No. Handphone
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFieldHeader('No. Handphone', isRequired: true),
              _buildVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 56,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: inputBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '+62',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInputContainer(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildFieldHelper(
            text: 'Digunakan untuk koordinasi darurat dan pembaruan jadwal trip',
          ),
          const SizedBox(height: 16),

          // 3. Email (Locked / Readonly)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFieldHeader('Email'),
              Row(
                children: const [
                  Icon(Icons.lock_outline, size: 12, color: Colors.grey),
                  SizedBox(width: 4),
                  Text(
                    'Terkunci',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildInputContainer(
            prefixIcon: Icons.mail_outline,
            suffixIcon: Icons.lock_outline,
            controller: _emailController,
            readOnly: true,
          ),
          const SizedBox(height: 6),
          _buildFieldHelper(
            text: 'Email terhubung dengan akun login dan tidak dapat diubah langsung demi keamanan.',
          ),
          const SizedBox(height: 16),

          // 4. Kota Asal (opsional)
          _buildFieldHeader('Kota Asal (opsional)'),
          const SizedBox(height: 6),
          _buildInputContainer(
            prefixIcon: Icons.location_on_outlined,
            controller: _kotaController,
          ),
          const SizedBox(height: 6),
          _buildFieldHelper(
            text: 'Membantu pemandu menentukan titik kumpul atau rekomendasi tiket penghubung',
          ),
        ],
      ),
    );
  }

  Widget _buildFieldHeader(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget _buildInputContainer({
    IconData? prefixIcon,
    IconData? suffixIcon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: inputBgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, color: Colors.black54, size: 18),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              keyboardType: keyboardType,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffixIcon != null)
            Icon(suffixIcon, color: Colors.grey, size: 18),
        ],
      ),
    );
  }

  Widget _buildFieldHelper({IconData? icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: Colors.grey),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 10, color: primaryColor),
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
    );
  }

  Widget _buildProtectedDataBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: inputBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: primaryColor.withOpacity(0.3)),
            ),
            child: Icon(Icons.shield_outlined, color: primaryColor, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Data Terlindungi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Identitas pribadi Anda hanya dibagikan kepada operator perjalanan berlisensi resmi Tripzy.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}