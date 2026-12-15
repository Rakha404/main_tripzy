import 'package:flutter/material.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);
  
  // State untuk menyimpan metode pembayaran yang dipilih
  String _selectedMethod = 'BCA';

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
            _buildTimerBanner(),
            const SizedBox(height: 16),
            _buildOrderSummaryCard(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pilih Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Biaya Rp 0', style: TextStyle(fontSize: 12, color: primaryColor)),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildSectionHeader('VIRTUAL ACCOUNT (BANK TRANSFER)'),
            _buildPaymentOption('BCA', 'BCA', 'BCA Virtual Account', 'Verifikasi otomatis 24 jam'),
            _buildPaymentOption('MANDIRI', 'MANDIRI', 'Mandiri Virtual Account', 'Verifikasi otomatis'),
            _buildPaymentOption('BNI', 'BNI', 'BNI Virtual Account', 'Verifikasi otomatis'),
            _buildPaymentOption('BRI', 'BRI', 'BRI Virtual Account', 'Verifikasi otomatis'),
            
            const SizedBox(height: 16),
            _buildSectionHeader('QRIS INSTANT (SEMUA BANK & E-WALLET)'),
            _buildPaymentOption('QRIS', 'QRIS', 'QRIS (GoPay, OVO, Dana, BCA, dll)', 'Otomatis terverifikasi real-time', isQris: true),
            
            const SizedBox(height: 16),
            _buildSectionHeader('E-WALLET DIRECT'),
            _buildPaymentOption('GOPAY', 'GOPAY', 'GoPay', 'Hubungkan akun GoPay kamu'),
            _buildPaymentOption('SPAY', 'SPAY', 'ShopeePay', 'Cashback hingga 5.000 koin', subtitleColor: const Color(0xFFC04C1C)),
            
            const SizedBox(height: 24),
            _buildSecurityBadge(),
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

  Widget _buildTimerBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEEDE1), // Warna oranye pastel muda
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Color(0xFFC04C1C), size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Selesaikan pembayaran dalam',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '11:58:17',
                  style: TextStyle(color: Color(0xFFC04C1C), fontWeight: FontWeight.bold, fontSize: 14),
                ),
              )
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 28.0),
            child: Text(
              'Batas akhir: 10 Des 2024, 23:58 WIB',
              style: TextStyle(fontSize: 11, color: const Color(0xFFC04C1C).withOpacity(0.8)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rincian Pesanan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F9FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=200&auto=format&fit=crop',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4EAEF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'OPEN TRIP',
                              style: TextStyle(fontSize: 9, color: primaryColor, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('Arek Adventure', style: TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text('Bromo Sunrise 2D1N', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 2),
                      const Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 12, color: Colors.black54),
                          SizedBox(width: 4),
                          Text('12 - 13 Des 2024', style: TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Jumlah Peserta', '4 Orang'),
          const SizedBox(height: 8),
          _buildSummaryRow('Harga Tiket (4x)', 'Rp 3.400.000', subtitle: 'Rp 850.000 x 4'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('Biaya Layanan & Asuransi ', style: TextStyle(fontSize: 12, color: Colors.black87)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFEBF4F6), borderRadius: BorderRadius.circular(4)),
                    child: Text('Gratis', style: TextStyle(fontSize: 9, color: primaryColor, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const Text('Rp 0', style: TextStyle(fontSize: 12, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Diskon Promo', '- Rp 0'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Tagihan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text('Rp 3.400.000', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {String? subtitle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
        Row(
          children: [
            if (subtitle != null) ...[
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(width: 8),
            ],
            Text(value, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildPaymentOption(String id, String logoText, String title, String subtitle, {Color? subtitleColor, bool isQris = false}) {
    bool isSelected = _selectedMethod == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = id;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? primaryColor.withOpacity(0.5) : Colors.transparent),
        ),
        child: Row(
          children: [
            // Placeholder untuk Logo Bank/E-Wallet
            Container(
              width: 46,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0).withOpacity(0.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                logoText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isQris ? const Color(0xFFC04C1C) : primaryColor,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: subtitleColor ?? Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            // Custom Radio Button
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryColor : const Color(0xFFD4D4D8),
                  width: isSelected ? 6 : 1.5,
                ),
                color: isSelected ? Colors.white : const Color(0xFFE2E8F0).withOpacity(0.5),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield_outlined, color: Colors.black87, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Transaksi 100% aman & terenkripsi oleh Tripzy Secure Payment',
              style: TextStyle(fontSize: 11, color: Colors.black87.withOpacity(0.8)),
              textAlign: TextAlign.center,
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
                Navigator.pushNamed(context, '/payment_success');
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