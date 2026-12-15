import 'package:flutter/material.dart';

class TicketDetailPage extends StatelessWidget {
  const TicketDetailPage({super.key});

  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBanner(),
            const SizedBox(height: 16),
            _buildMainTicketCard(),
            const SizedBox(height: 16),
            _buildContactCard(),
            const SizedBox(height: 16),
            _buildLocationCard(),
            const SizedBox(height: 16),
            _buildPassengerCard(),
            const SizedBox(height: 16),
            _buildInclusionsCard(),
            const SizedBox(height: 16),
            _buildPaymentCard(),
            const SizedBox(height: 16),
            _buildHelpCenterBanner(),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text('Detail Pesanan & E-Tike...', style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
      actions: [
        IconButton(icon: const Icon(Icons.share_outlined, color: Colors.black87), onPressed: () {}),
        IconButton(icon: const Icon(Icons.file_download_outlined, color: Colors.black87), onPressed: () {}),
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

  Widget _buildStatusBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('E-Tiket Terkonfirmasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF065F46))),
                Text('Manifest resmi dikirim ke Biro Nusantara', style: TextStyle(fontSize: 11, color: const Color(0xFF065F46).withOpacity(0.8))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(4)),
            child: const Text('LIHAT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
          )
        ],
      ),
    );
  }

  Widget _buildMainTicketCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          // Bagian Atas
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Light Blue Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF0F9FD), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: primaryColor, size: 16),
                          const SizedBox(width: 8),
                          Text('PEMBAYARAN LUNAS\n(PAID)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor, height: 1.2)),
                        ],
                      ),
                      const Text('Lunas:\n19 Mei 2026\n14:22', textAlign: TextAlign.right, style: TextStyle(fontSize: 10, color: Colors.black87)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('KODE PEMBAYARAN', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('#BK-789012', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.copy, size: 14),
                      label: const Text('Salin', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(4)),
                      child: const Text('OPEN TRIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.verified, size: 14, color: Colors.green),
                    const SizedBox(width: 4),
                    const Text('Biro Wisata\nNusantara', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, height: 1.1)),
                    const Spacer(),
                    const Text('Mitra\nTerverifikasi', textAlign: TextAlign.right, style: TextStyle(fontSize: 9, color: Colors.grey, height: 1.1)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Open Trip Bromo Sunrise &\nSavana 2H1M', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.2)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Jadwal Keberangkatan', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 4),
                          const Text('25 - 26 Apr 2026', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                          Text('2 Hari 1 Malam', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Waktu Kumpul', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 4),
                          const Text('00:30 WIB', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFC2410C))),
                          Text('Dini Hari (On Time)', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
          
          // Dashed Divider
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: MyDashedDivider(color: Colors.grey),
          ),
          
          // Bagian Bawah (Kode Booking)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline, color: Color(0xFF10B981), size: 14),
                      SizedBox(width: 4),
                      Text('VERIFIKASI MANUAL READY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(
                    children: [
                      const Text('KODE BOOKING RESMI', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('#BK-789012', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade300)),
                            child: const Row(
                              children: [
                                Icon(Icons.copy, size: 12, color: Colors.grey),
                                SizedBox(width: 4),
                                Text('Salin', style: TextStyle(fontSize: 10, color: Colors.black87)),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text('Status Manifest: Terdaftar Valid', style: TextStyle(fontSize: 11, color: Colors.black87)),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('TPY-8812-789012-03P', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(
                  'Cukup tunjukkan kode booking ini kepada Tour Leader/Driver saat penjemputan untuk checklist manifest. Verifikasi peserta menggunakan kode booking resmi, tanpa perlu pemindaian QR code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.4),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFDCFCE7), shape: BoxShape.circle),
                child: const Icon(Icons.chat_bubble_outline, color: Color(0xFF15803D), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(4)),
                      child: const Text('AKSES TERBUKA', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                    ),
                    const SizedBox(height: 4),
                    const Text('Kontak Resmi Biro Wisata Dibuka', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text('Koordinasi penjemputan langsung dengan Tour Leader operasional.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PIC Tour Leader:', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              const Text('Budi Santoso (Koordinator Lapangan)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('WhatsApp Resmi:', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              const Text('+62 812-3456-7890', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('DRAFT PESAN OTOMATIS:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 12, color: primaryColor),
                        const SizedBox(width: 4),
                        Text('Auto-Format', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '"Halo Biro Wisata Nusantara, saya Rina Anggraini pemesan trip Bromo Sunrise (#BK-789012) untuk 3 pax. Titik jemput: Stasiun Malang Kota Baru (00:30 WIB). Mohon info nomor kontak driver & no. plat armada."',
                  style: TextStyle(fontSize: 11, color: Colors.black87, fontStyle: FontStyle.italic, height: 1.4),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.white),
              label: const Text('Hubungi Biro via WhatsApp', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: primaryColor, size: 18),
                  const SizedBox(width: 8),
                  const Text('Titik Jemput & Penugasan Unit', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(4)),
                child: const Text('READY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
              )
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.door_sliding_outlined, color: Color(0xFFC2410C), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stasiun Malang Kota Baru (Pintu Barat)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text('Jl. Trunojoyo No.10, Klojen, Malang — Standby jam 00:30 WIB.', style: TextStyle(fontSize: 11, color: Colors.grey.shade700, height: 1.3)),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.directions_bus_outlined, size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('Armada Shuttle', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Isuzu Elf Long', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                      Text('Kursi A1, A2, A3', style: TextStyle(fontSize: 11, color: primaryColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.directions_car_outlined, size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('Unit Wisata', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Jeep TNBTS #01', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const Text('6 Pax / Unit (Group A)', style: TextStyle(fontSize: 11, color: Color(0xFF047857), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPassengerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.people_outline, color: primaryColor, size: 18),
                  const SizedBox(width: 8),
                  const Text('Data Peserta Manifest', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF0F9FD), borderRadius: BorderRadius.circular(12)),
                child: Text('3 Wisatawan', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor)),
              )
            ],
          ),
          const SizedBox(height: 16),
          _buildPassengerItem('1', 'Rina Anggraini', 'Kursi A1', '350708602950001', isPemesan: true, extraPhone: '• +62-812-3578-9432'),
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Divider(color: Colors.grey.shade200, height: 1)),
          _buildPassengerItem('2', 'Dimas Prasetyo', 'Kursi A2', '3507081109120002'),
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Divider(color: Colors.grey.shade200, height: 1)),
          _buildPassengerItem('3', 'Nadya Utami', 'Kursi A3', '3507084507960003'),
        ],
      ),
    );
  }

  Widget _buildPassengerItem(String number, String name, String seat, String nik, {bool isPemesan = false, String? extraPhone}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isPemesan ? primaryColor : const Color(0xFFF1F5F9),
          child: Text(number, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isPemesan ? Colors.white : Colors.grey.shade700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                      if (isPemesan) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(4)),
                          child: const Text('Pemesan', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                        )
                      ]
                    ],
                  ),
                  Text(seat, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor)),
                ],
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  children: [
                    TextSpan(text: 'NIK: $nik '),
                    if (extraPhone != null) TextSpan(text: extraPhone),
                    const TextSpan(text: ' • Dewasa'),
                  ],
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildInclusionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF10B981), size: 18),
              SizedBox(width: 8),
              Text('Fasilitas Termasuk (Inklusi)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 16),
          _buildInclusionRow(Icons.directions_car_outlined, 'Jeep Hardtop 4x4 (6 Pax/Unit)', Icons.confirmation_num_outlined, 'Tiket Masuk Resmi TNBTS'),
          const SizedBox(height: 12),
          _buildInclusionRow(Icons.local_gas_station_outlined, 'Driver, BBM & Retribusi Parkir', Icons.camera_alt_outlined, 'Tour Leader & Foto Guide'),
          const SizedBox(height: 12),
          _buildInclusionRow(Icons.masks_outlined, 'Masker Debu & Air Mineral', Icons.bed_outlined, 'Homestay Bintang 3 Sukapura'),
        ],
      ),
    );
  }

  Widget _buildInclusionRow(IconData icon1, String text1, IconData icon2, String text2) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon1, size: 14, color: primaryColor),
              const SizedBox(width: 8),
              Expanded(child: Text(text1, style: const TextStyle(fontSize: 11, color: Colors.black87))),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon2, size: 14, color: primaryColor),
              const SizedBox(width: 8),
              Expanded(child: Text(text2, style: const TextStyle(fontSize: 11, color: Colors.black87))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.receipt_long_outlined, color: primaryColor, size: 18),
                  const SizedBox(width: 8),
                  const Text('Rincian Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFF0F9FD), borderRadius: BorderRadius.circular(4)),
                child: Text('OPEN SETTLED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: primaryColor)),
              )
            ],
          ),
          const SizedBox(height: 16),
          _buildPaymentRow('Harga Paket (3 Peserta)', '3 x Rp 450.000 = Rp 1.350.000'),
          const SizedBox(height: 8),
          _buildPaymentRow('Asuransi Tripzy Shield (3 Pax)', 'Gratis (Covered)', valueColor: const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _buildPaymentRow('Biaya Transaksi / Layanan', 'Rp 0'),
          const SizedBox(height: 8),
          _buildPaymentRow('Metode Pembayaran', 'QRIS (Midtrans Auto-Verify)'),
          Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.grey.shade200, height: 1)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Dibayar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text('Rp 1.350.000', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPaymentRow(String title, String value, {Color valueColor = Colors.black87}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }

  Widget _buildHelpCenterBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFFF0F9FD), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.headset_mic_outlined, color: primaryColor, size: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kendala di Titik Kumpul?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                  Text('CS Tripzy Standby 24 Jam via button', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
          Text('Hubungi CS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor)),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.file_download_outlined, size: 18, color: Colors.white),
              label: const Text('Unduh E-Tiket PDF', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
            child: IconButton(
              icon: const Icon(Icons.share_outlined, color: Colors.black87),
              onPressed: () {},
            ),
          )
        ],
      ),
    );
  }
}

// Widget Bantuan untuk Garis Putus-putus
class MyDashedDivider extends StatelessWidget {
  final double height;
  final Color color;

  const MyDashedDivider({this.height = 1, this.color = Colors.grey, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        final dashHeight = height;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}