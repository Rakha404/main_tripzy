import 'package:flutter/material.dart';

class BookingTripPage extends StatefulWidget {
  const BookingTripPage({super.key});

  @override
  State<BookingTripPage> createState() => _BookingTripPageState();
}

class _BookingTripPageState extends State<BookingTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);
  final Color inputFillColor = const Color(0xFFF0F5F9);
  
  int _participantCount = 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTripSummaryCard(),
            const SizedBox(height: 16),
            _buildParticipantCountCard(),
            const SizedBox(height: 16),
            _buildPickupPointCard(),
            const SizedBox(height: 24),
            _buildSectionTitle(
              'Data Peserta ($_participantCount Orang)', 
              'Dibutuhkan untuk validasi tiket resmi TNBTS & proteksi asuransi jiwa.'
            ),
            const SizedBox(height: 16),
            _buildParticipantForms(),
            const SizedBox(height: 16),
            _buildNotesCard(),
            const SizedBox(height: 16),
            _buildCostDetailsCard(),
            const SizedBox(height: 16),
            _buildTimerWarning(),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Booking Trip',
        style: TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline, color: Colors.black87),
          onPressed: () {},
        ),
        Container(
          margin: const EdgeInsets.only(right: 16, left: 8),
          child: CircleAvatar(
            radius: 14,
            backgroundColor: primaryColor,
            child: const Icon(Icons.person, size: 18, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildTripSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=200&auto=format&fit=crop',
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: inputFillColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Open Trip',
                    style: TextStyle(fontSize: 10, color: primaryColor, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Bromo Sunrise 2D1N',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text(
                      'Arek Adventure Malang',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.verified, color: primaryColor, size: 14),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        const Text('12 - 13 Des 2024', style: TextStyle(fontSize: 11, color: Colors.black87)),
                      ],
                    ),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(color: Colors.black87),
                        children: [
                          TextSpan(text: 'Rp 850.000', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          TextSpan(text: ' /org', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildParticipantCountCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLabelWithAsterisk('Jumlah orang'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    const Text('Sisa 4 kursi', style: TextStyle(fontSize: 10, color: Colors.black87)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: inputFillColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      onPressed: () {
                        if (_participantCount > 1) setState(() => _participantCount--);
                      },
                    ),
                    Text(
                      '$_participantCount',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: () {
                        if (_participantCount < 4) setState(() => _participantCount++);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Text('Orang', style: TextStyle(fontSize: 14, color: Colors.black87)),
              const Spacer(),
              const Text('Maksimal 4 kursi', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPickupPointCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabelWithAsterisk('Titik penjemputan'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: inputFillColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: Colors.black54, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Terminal Purabaya (Bungurasih) • 19...',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.schedule, size: 14, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pastikan datang 30 menit sebelum jadwal penjemputan armada.',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700, height: 1.4),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
      ],
    );
  }

  Widget _buildParticipantForms() {
    List<Widget> forms = [];
    for (int i = 1; i <= _participantCount; i++) {
      forms.add(
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: i == 1 ? primaryColor : const Color(0xFFD4E6EC),
                    child: Text('$i', style: TextStyle(color: i == 1 ? Colors.white : primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Text('Peserta $i', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Spacer(),
                  if (i == 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(12)),
                      child: const Text('PEMESAN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                ],
              ),
              const SizedBox(height: 16),
              
              if (i == 1) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: inputFillColor, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      Icon(Icons.account_circle_outlined, size: 16, color: primaryColor),
                      const SizedBox(width: 8),
                      Text('Terisi otomatis sesuai profil akun Tripzy kamu', style: TextStyle(fontSize: 11, color: Colors.grey.shade800)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField('Nama lengkap', true, initialValue: 'Dimas Arya Pratama'),
                const SizedBox(height: 12),
                _buildTextField('No. Handphone / WhatsApp', true, initialValue: '0812-3456-7890'),
                const SizedBox(height: 12),
                _buildTextField('Email', false, initialValue: 'dimas.arya@email.com'),
              ] else if (i == 2) ...[
                _buildTextField('Nama lengkap', true, initialValue: 'Rian Kurniawan'),
                const SizedBox(height: 12),
                _buildTextField('No. Handphone', false, initialValue: '0821-9876-5432'),
              ] else if (i == 3) ...[
                _buildTextField('Nama lengkap', true, initialValue: 'Siti Sarah Nurhaliza'),
                const SizedBox(height: 12),
                _buildTextField('No. Handphone', false, hintText: 'Contoh: 08123456xxx'),
              ] else ...[
                _buildTextField('Nama lengkap', true, hintText: 'Sesuai KTP / Paspor'),
                const SizedBox(height: 12),
                _buildTextField('No. Handphone', false, hintText: 'Contoh: 08123456xxx'),
              ],
            ],
          ),
        )
      );
    }
    return Column(children: forms);
  }

  Widget _buildTextField(String label, bool isRequired, {String? hintText, String? initialValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithAsterisk(label, isRequired: isRequired),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: initialValue,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            filled: true,
            fillColor: inputFillColor,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        )
      ],
    );
  }

  Widget _buildLabelWithAsterisk(String label, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
        children: [
          TextSpan(text: label),
          if (isRequired) const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
          if (!isRequired) const TextSpan(text: ' (opsional)', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLabelWithAsterisk('Catatan', isRequired: false),
              const Text('0/200', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Contoh: Mohon sediakan kursi baris depan untuk peserta lansia / ada riwayat asma ringan',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.4),
              filled: true,
              fillColor: inputFillColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCostDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rincian Biaya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Paket Bromo Sunrise (x4 org)', style: TextStyle(fontSize: 12, color: Colors.black87)),
              const Text('Rp 3.400.000', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Biaya Layanan & Asuransi TNBTS', style: TextStyle(fontSize: 12, color: Colors.black87)),
              Text('Gratis', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryColor)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Tagihan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text('Rp 3.400.000', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: inputFillColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.timer_outlined, color: Colors.deepOrange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 11, color: Colors.grey.shade800, height: 1.4),
                children: const [
                  TextSpan(text: 'Selesaikan pembayaran maksimal '),
                  TextSpan(text: '12 jam', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                  TextSpan(text: ' setelah konfirmasi formulir. Pesanan akan otomatis dibatalkan jika melewati batas waktu.'),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Pembayaran', style: TextStyle(fontSize: 10, color: Colors.grey)),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.black87),
                    children: [
                      TextSpan(text: 'Rp --', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextSpan(text: ' / trip', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/payment');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Row(
                children: [
                  Text('Lanjut Pembayaran', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}