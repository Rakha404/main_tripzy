import 'package:flutter/material.dart';
import 'components/custom_bottom_nav.dart';

class TripzyLensPage extends StatefulWidget {
  const TripzyLensPage({super.key});

  @override
  State<TripzyLensPage> createState() => _TripzyLensPageState();
}

enum LensState { defaultView, scanning, success }

class _TripzyLensPageState extends State<TripzyLensPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);

  // Status tampilan Lens
  LensState _currentState = LensState.defaultView;

  void _startScanning() {
    setState(() {
      _currentState = LensState.scanning;
    });

    // Simulasi proses scanning AI selama 3 detik lalu masuk ke tampilan Success
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _currentState == LensState.scanning) {
        setState(() {
          _currentState = LensState.success;
        });
      }
    });
  }

  void _resetToDefault() {
    setState(() {
      _currentState = LensState.defaultView;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildCurrentBody(),
      ),
      floatingActionButton: const CustomLensFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }

  Widget _buildCurrentBody() {
    switch (_currentState) {
      case LensState.scanning:
        return _buildScanningView();
      case LensState.success:
        return _buildSuccessView();
      case LensState.defaultView:
        return _buildDefaultView();
    }
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
            child: const Icon(Icons.search, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Text(
            'Tripzy Lens',
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.black87),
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

  // ==========================================
  // TAMPILAN 1: DEFAULT VIEW
  // ==========================================
  Widget _buildDefaultView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildUploadCard(),
        const SizedBox(height: 16),
        _buildTipsCard(),
        const SizedBox(height: 24),
        _buildHistorySection(),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, color: Color(0xFFC04C1C), size: 8),
            const SizedBox(width: 6),
            const Text(
              'VISUAL SEARCH ENGINE',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFC04C1C), letterSpacing: 0.5),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Tripzy Lens',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          'Temukan trip dari sebuah foto',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EFF8)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: const Color(0xFFD9ECF7),
            child: Icon(Icons.camera_alt_outlined, color: primaryColor, size: 28),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ambil foto atau pilih dari galeri',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            'Format JPG, PNG (maks. 10MB)',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startScanning,
              icon: const Icon(Icons.camera_alt_outlined, size: 18, color: Colors.white),
              label: const Text('Ambil Foto', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startScanning,
              icon: Icon(Icons.photo_library_outlined, size: 18, color: primaryColor),
              label: Text('Pilih dari Galeri', style: TextStyle(color: primaryColor, fontSize: 13, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_user_outlined, size: 14, color: primaryColor),
              const SizedBox(width: 6),
              Text(
                'Pencarian aman & instan via open-trip AI model',
                style: TextStyle(fontSize: 11, color: primaryColor, fontWeight: FontWeight.w500),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTipsCard() {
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFFFEDD5), shape: BoxShape.circle),
                child: const Icon(Icons.lightbulb_outline, color: Color(0xFFC04C1C), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tips foto optimal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 2),
                    Text(
                      'Pastikan ada sesuatu yang ikonik di tempat itu supaya hasilnya akurat.',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.3),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildTipImageCard(
                  'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=200&auto=format&fit=crop',
                  'Gunung & Alam',
                  Icons.landscape,
                ),
                const SizedBox(width: 12),
                _buildTipImageCard(
                  'https://images.unsplash.com/photo-1609949279531-cf48d64bed89?q=80&w=200&auto=format&fit=crop',
                  'Candi & Budaya',
                  Icons.account_balance,
                ),
                const SizedBox(width: 12),
                _buildTipImageCard(
                  'https://images.unsplash.com/photo-1516690553959-71a414d6b9b6?q=80&w=200&auto=format&fit=crop',
                  'Pantai & Bahari',
                  Icons.beach_access,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTipImageCard(String imageUrl, String label, IconData fallbackIcon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                width: 100,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 80,
                    color: const Color(0xFFE2E8F0),
                    child: Icon(fallbackIcon, color: primaryColor, size: 32),
                  );
                },
              ),
            ),
            Positioned(
              top: 4, right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, size: 10, color: Colors.green),
                    SizedBox(width: 2),
                    Text('Pas', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
              ),
            )
          ],
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }

  Widget _buildHistorySection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Riwayat Pencarian Lens', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            TextButton(
              onPressed: () {},
              child: Text('Hapus', style: TextStyle(fontSize: 12, color: primaryColor)),
            )
          ],
        ),
        const SizedBox(height: 8),
        _buildHistoryItem(Icons.landscape_outlined, 'Gunung Bromo', 'Terdeteksi • 2 jam lalu', '8 Trip'),
        const SizedBox(height: 12),
        _buildHistoryItem(Icons.volcano_outlined, 'Kawah Ijen (Blue Fire)', 'Terdeteksi • Kemarin', '4 Trip'),
      ],
    );
  }

  Widget _buildHistoryItem(IconData icon, String title, String subtitle, String tripCount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Color(0xFFF0F9FD), shape: BoxShape.circle),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Text(tripCount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFC04C1C))),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN 2: SCANNING VIEW
  // ==========================================
  Widget _buildScanningView() {
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.center_focus_weak, size: 16, color: primaryColor),
                const SizedBox(width: 6),
                Text(
                  'PENCARIAN VISUAL',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Tripzy Lens',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          'Temukan trip dari sebuah foto',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),

        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.network(
                'https://indonesiajuara.asia/wp-content/uploads/2025/07/Bukit-Kingkong-Bromo-Bromo-Tour-IndonesiaJuara-Trip_11zon_11zon.webp',
                height: 420,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 420,
                    color: Colors.grey.shade400,
                    child: const Icon(Icons.image, size: 80, color: Colors.white),
                  );
                },
              ),
              Positioned(
                top: 20, left: 20,
                child: Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white, width: 3),
                      left: BorderSide(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20, right: 20,
                child: Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white, width: 3),
                      right: BorderSide(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.9)),
                ),
              ),
              Positioned(
                bottom: 16, left: 16, right: 16,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Lagi dikenali...', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                                Text('Mencocokkan landmark dengan katalog o...', style: TextStyle(fontSize: 11, color: Colors.grey.shade600), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          children: [
                            _buildScanStatusRow(Icons.check_circle_outlined, 'Foto berhasil diunggah', isCompleted: true),
                            const SizedBox(height: 8),
                            _buildScanStatusRow(Icons.brightness_1, 'Memindai bentang alam & landmark...', isActive: true),
                            const SizedBox(height: 8),
                            _buildScanStatusRow(Icons.panorama_fish_eye, 'Menyiapkan rekomendasi paket trip...', isPending: true),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _resetToDefault,
            icon: const Icon(Icons.close, size: 18, color: Colors.black87),
            label: const Text('Batal', style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildScanStatusRow(IconData icon, String text, {bool isCompleted = false, bool isActive = false, bool isPending = false}) {
    Color iconColor = Colors.grey.shade400;
    Color textColor = Colors.grey.shade500;
    FontWeight fontWeight = FontWeight.normal;

    if (isCompleted) {
      iconColor = const Color(0xFF047857);
      textColor = Colors.black87;
      fontWeight = FontWeight.w600;
    } else if (isActive) {
      iconColor = primaryColor;
      textColor = Colors.black87;
      fontWeight = FontWeight.w600;
    }

    return Row(
      children: [
        Icon(icon, size: isActive ? 10 : 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 11, color: textColor, fontWeight: fontWeight)),
        )
      ],
    );
  }

  // ==========================================
  // TAMPILAN 3: SUCCESS VIEW (Hasil Deteksi Bromo)
  // ==========================================
  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kartu Hasil AI Deteksi Landmark
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      'https://indonesiajuara.asia/wp-content/uploads/2025/07/Bukit-Kingkong-Bromo-Bromo-Tour-IndonesiaJuara-Trip_11zon_11zon.webp',
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(width: 76, height: 76, color: Colors.grey.shade300),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: Color(0xFF0284C7)),
                            const SizedBox(width: 4),
                            Text(
                              'Dikenali: Gunung Bromo',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Gunung Bromo',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFFC04C1C)),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                'Kab. Probolinggo & Malang, Jawa Timur',
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)),
                              child: const Text('Akurasi 93%', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)),
                              child: const Text('Landmark Cocok', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                            ),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFFF0F9FD), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Icon(Icons.landscape, size: 16, color: primaryColor),
                    const SizedBox(width: 8),
                    const Text('Spot ideal: Sunrise Penanjakan 1', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.black87)),
                    const Spacer(),
                    const Text('2.329 MDPL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tombol Pindai Foto Lain
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _resetToDefault,
            icon: const Icon(Icons.camera_alt_outlined, size: 16, color: Colors.black87),
            label: const Text('Pindai Foto Lain', style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Header Daftar Trip Ke Gunung Bromo
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text('Trip ke Gunung Bromo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(10)),
                  child: const Text('3 Paket', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                ),
              ],
            ),
            const Text('Tersedia', style: TextStyle(fontSize: 11, color: Color(0xFFC04C1C), fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 12),

        // Card Trip 1: Bromo Sunrise 2D1N
        _buildTripCard(
          imageUrl: 'https://images.unsplash.com/photo-1616450650965-0672e825a075?q=80&w=600&auto=format&fit=crop',
          badgeText: '2D1N (Midnight)',
          seatLeft: 'Sisa 4 kursi',
          organizer: 'Arek Adventure Malang • Malang Hub',
          title: 'Bromo Sunrise 2D1N (Midnight & Kawah)',
          date: '12 - 13 Des 2026',
          rating: '4.9 (284)',
          price: 'Rp 850.000',
        ),
        const SizedBox(height: 16),

        // Card Trip 2: Bromo Milky Way & Camping
        _buildTripCard(
          imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=600&auto=format&fit=crop',
          badgeText: 'Camping & Astrophoto',
          seatLeft: 'Sisa 6 kursi',
          organizer: 'Cakrawala Tour • Surabaya Hub',
          title: 'Bromo Milky Way & Camping 2D1N',
          date: '15 - 16 Des 2026',
          rating: '4.8 (112)',
          price: 'Rp 975.000',
        ),
        const SizedBox(height: 24),

        // Section Rekomendasi Vibe Serupa
        Row(
          children: [
            const Icon(Icons.terrain, color: Color(0xFFC04C1C), size: 16),
            const SizedBox(width: 6),
            const Text('Rekomendasi Vibe Serupa', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        const SizedBox(height: 2),
        Text('Destinasi pegunungan & lanskap vulkanik di Jawa Timur', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        const SizedBox(height: 12),

        // Card Vibe Serupa 1: Kawah Ijen
        _buildTripCard(
          imageUrl: 'https://indonesiakaya.com/wp-content/uploads/2020/10/kawah-ijen-5.jpg',
          badgeText: 'Blue Fire + Safari',
          seatLeft: 'Sisa 2 kursi',
          organizer: 'Banyuwangi Trip ID • Banyuwangi',
          title: 'Kawah Ijen Blue Fire & Baluran 2D1N',
          date: '20 - 21 Des 2026',
          rating: '4.9 (190)',
          price: 'Rp 750.000',
        ),
        const SizedBox(height: 16),

        // Card Vibe Serupa 2: Sunrise B29
        _buildTripCard(
          imageUrl: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?q=80&w=600&auto=format&fit=crop',
          badgeText: '1 Hari Trip',
          seatLeft: 'Tersedia 8 kursi',
          organizer: 'Lumajang Explore • Lumajang',
          title: 'Sunrise B29 Negeri di Atas Awan',
          date: '22 Des 2026',
          rating: '4.7 (86)',
          price: 'Rp 450.000',
        ),
        const SizedBox(height: 20),

        // Banner Tips Perlengkapan Bromo
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE).withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBAE6FD)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(Icons.lightbulb_outline, color: primaryColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tips Perlengkapan Bromo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(
                      'Suhu subuh berkisar 5°C - 10°C. Siapkan jaket windbreaker tebal, kupluk, masker debu pasir, dan sarung tangan sebelum jadwal berangkat tengah malam.',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade700, height: 1.3),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),

        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildTripCard({
    required String imageUrl,
    required String badgeText,
    required String seatLeft,
    required String organizer,
    required String title,
    required String date,
    required String rating,
    required String price,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                child: Image.network(
                  imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(height: 160, color: Colors.grey.shade300),
                ),
              ),
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.white, size: 10),
                      const SizedBox(width: 4),
                      Text(badgeText, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFEA580C), borderRadius: BorderRadius.circular(12)),
                  child: Text(seatLeft, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified, size: 12, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(organizer, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    const SizedBox(width: 12),
                    const Icon(Icons.star, size: 12, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(rating, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BIAYA PER ORANG', style: TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
                        Text(price, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryColor)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/detail_trip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: const Text('Detail Trip', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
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
}