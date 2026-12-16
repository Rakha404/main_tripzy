import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFD35400);

  // FocusNode untuk mengatur perpindahan otomatis antar kotak input
  final FocusNode _focusNode1 = FocusNode();
  final FocusNode _focusNode2 = FocusNode();
  final FocusNode _focusNode3 = FocusNode();
  final FocusNode _focusNode4 = FocusNode();

  @override
  void dispose() {
    _focusNode1.dispose();
    _focusNode2.dispose();
    _focusNode3.dispose();
    _focusNode4.dispose();
    super.dispose();
  }

  // Widget helper untuk membuat kotak input OTP
  Widget _buildOtpBox(FocusNode currentFocus, FocusNode? nextFocus) {
    return SizedBox(
      width: 60,
      height: 60,
      child: TextFormField(
        focusNode: currentFocus,
        autofocus: currentFocus == _focusNode1, // Auto fokus di kotak pertama
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1, // Maksimal 1 karakter per kotak
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: "", // Menyembunyikan teks indikator maxLength (0/1)
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryColor, width: 2),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && nextFocus != null) {
            // Pindah ke kotak selanjutnya jika sudah diisi
            FocusScope.of(context).requestFocus(nextFocus);
          } else if (value.isEmpty) {
            // Jika dihapus, tetap di kotak saat ini (bisa dimodifikasi untuk mundur)
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Verifikasi OTP',
          style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Ikon Email
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mark_email_read_outlined,
                size: 60,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            
            // Judul
            const Text(
              'Verifikasi Kode OTP',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            
            // Subjudul
            RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                children: [
                  TextSpan(text: 'Kode OTP telah dikirimkan ke '),
                  TextSpan(
                    text: 'user@email.com\n', // Nantinya bisa dinamis dari variabel
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  TextSpan(text: 'Buka email Anda untuk melihatnya.'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Baris Input OTP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOtpBox(_focusNode1, _focusNode2),
                _buildOtpBox(_focusNode2, _focusNode3),
                _buildOtpBox(_focusNode3, _focusNode4),
                _buildOtpBox(_focusNode4, null), // Kotak terakhir tidak punya nextFocus
              ],
            ),
            const SizedBox(height: 32),

            // Indikator Kirim Ulang
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Kirim ulang kode dalam ',
                  style: TextStyle(color: Colors.black54),
                ),
                Text(
                  '00:52', // Timer statis untuk UI, bisa dibuat dinamis menggunakan Timer
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Tombol Verifikasi & Lanjutkan
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Navigasi ke halaman Verifikasi OTP (jika ada proses loading) atau New Password
                  Navigator.pushNamed(context, '/verifikasi_otp');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Verifikasi & Lanjutkan',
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
          ],
        ),
      ),
    );
  }
}