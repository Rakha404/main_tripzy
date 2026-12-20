import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/booking_service.dart';
import 'services/trip_service.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);

  final BookingService _bookingService = BookingService();
  final TripService _tripService = TripService();

  bool _hasInit = false;
  bool _isCreatingPayment = false;
  bool _isCheckingStatus = false;

  Map<String, dynamic> _booking = {};
  Map<String, dynamic> _trip = {};
  Map<String, String> _authHeaders = {};
  int _participantCount = 1;
  num _totalPrice = 0;
  String _pickupLabel = '-';

  String? _snapToken;
  String? _redirectUrl;
  Timer? _countdownTimer;
  Duration _remaining = const Duration(hours: 12);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInit) {
      _hasInit = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        if (args['booking'] is Map) {
          _booking = Map<String, dynamic>.from(args['booking'] as Map);
        }
        if (args['trip'] is Map) {
          _trip = Map<String, dynamic>.from(args['trip'] as Map);
        }
        _participantCount = num.tryParse(
              (args['participantCount'] ?? _booking['participantCount'] ?? 1)
                  .toString(),
            )?.toInt() ??
            1;
        _totalPrice = num.tryParse(
              (args['totalPrice'] ??
                      _booking['totalAmount'] ??
                      _booking['totalPrice'] ??
                      0)
                  .toString(),
            ) ??
            0;
        _pickupLabel = args['pickupLabel']?.toString() ?? '-';
      }
      _loadHeaders();
      _startCountdown();
    }
  }

  Future<void> _loadHeaders() async {
    final headers = await _tripService.getAuthHeaders();
    if (mounted) setState(() => _authHeaders = headers);
  }

  void _startCountdown() {
    final expRaw = _booking['expiresAt'] ?? _booking['paymentDeadline'];
    final exp = expRaw != null ? DateTime.tryParse(expRaw.toString()) : null;
    if (exp != null) {
      final diff = exp.difference(DateTime.now());
      _remaining = diff.isNegative ? Duration.zero : diff;
    }

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining.inSeconds <= 0) {
        _countdownTimer?.cancel();
        return;
      }
      setState(() => _remaining -= const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _bookingId => _booking['id']?.toString() ?? '';

  String _formatCountdown(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatRupiah(num value) {
    final str = value.toInt().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return 'Rp $buffer';
  }

  String _formatDate(dynamic raw) {
    if (raw == null) return '-';
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return raw.toString().split('T').first;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String? _resolveTripImageUrl() {
    final tripId = _trip['id']?.toString() ?? '';
    if (tripId.isEmpty) return null;

    final cover = _trip['coverImage'] ?? _trip['primaryImage'] ?? _trip['thumbnail'];
    if (cover is Map && cover['id'] != null) {
      return _tripService.imageUrl(tripId, cover['id'].toString());
    }
    if (cover is String && cover.startsWith('http')) return cover;

    final images = _trip['images'];
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      if (first is Map && first['id'] != null) {
        return _tripService.imageUrl(tripId, first['id'].toString());
      }
      if (first is String && first.startsWith('http')) return first;
    }
    return null;
  }

  void _showSnack(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : primaryColor,
      ),
    );
  }

  Future<void> _payWithMidtrans() async {
    if (_bookingId.isEmpty) {
      _showSnack('ID pesanan tidak ditemukan.');
      return;
    }

    setState(() => _isCreatingPayment = true);
    try {
      final res = await _bookingService.createPayment(_bookingId);
      final token = (res['snapToken'] ?? res['token'])?.toString();
      final url = (res['redirectUrl'] ?? res['redirect_url'] ?? res['paymentUrl'])
          ?.toString();

      if (!mounted) return;
      setState(() {
        _snapToken = token;
        _redirectUrl = url;
      });

      _showPaymentSheet(token: token, redirectUrl: url);
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isCreatingPayment = false);
    }
  }

  Future<void> _checkPaymentStatus() async {
    if (_bookingId.isEmpty) return;

    setState(() => _isCheckingStatus = true);
    try {
      final statusRes = await _bookingService.getPaymentStatus(_bookingId);
      final rawStatus = (statusRes['paymentStatus'] ??
              statusRes['status'] ??
              statusRes['transactionStatus'] ??
              '')
          .toString()
          .toUpperCase();

      if (!mounted) return;
      final isPaid = rawStatus == 'PAID' ||
          rawStatus == 'SETTLEMENT' ||
          rawStatus == 'CAPTURE' ||
          rawStatus == 'SUCCESS' ||
          rawStatus == 'CONFIRMED';

      if (isPaid) {
        Navigator.pushReplacementNamed(
          context,
          '/payment_success',
          arguments: {
            'booking': _booking,
            'trip': _trip,
            'participantCount': _participantCount,
            'totalPrice': _totalPrice,
            'pickupLabel': _pickupLabel,
            'paymentMethod': (statusRes['paymentMethod'] ??
                    statusRes['paymentType'] ??
                    'Midtrans Snap')
                .toString(),
          },
        );
      } else {
        _showSnack(
          'Status pembayaran saat ini: ${rawStatus.isEmpty ? "MENUNGGU" : rawStatus}',
          isError: false,
        );
      }
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isCheckingStatus = false);
    }
  }

  void _showPaymentSheet({String? token, String? redirectUrl}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Link Pembayaran Midtrans Snap Siap',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Selesaikan pembayaran lewat URL Midtrans di browser, lalu klik "Cek Status Pembayaran".',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              if (redirectUrl != null && redirectUrl.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    redirectUrl,
                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: redirectUrl));
                      _showSnack('URL pembayaran disalin!', isError: false);
                    },
                    icon: Icon(Icons.copy, size: 16, color: primaryColor),
                    label: Text(
                      'Salin Link Pembayaran',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),
              ] else if (token != null && token.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Snap Token: $token',
                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: token));
                      _showSnack('Snap token disalin!', isError: false);
                    },
                    icon: Icon(Icons.copy, size: 16, color: primaryColor),
                    label: Text(
                      'Salin Snap Token',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _checkPaymentStatus();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Saya Sudah Bayar • Cek Status',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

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
            const SizedBox(height: 20),
            _buildMidtransInfoCard(),
            if (_redirectUrl != null || _snapToken != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isCheckingStatus ? null : _checkPaymentStatus,
                  icon: _isCheckingStatus
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.refresh, color: primaryColor, size: 18),
                  label: Text(
                    'Cek Status Pembayaran',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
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
        'Pembayaran',
        style: TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildTimerBanner() {
    final code = (_booking['bookingCode'] ?? _booking['code'] ?? '').toString();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEEDE1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                color: Color(0xFFC04C1C),
                size: 20,
              ),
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
                child: Text(
                  _formatCountdown(_remaining),
                  style: const TextStyle(
                    color: Color(0xFFC04C1C),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(
                'Kode Booking: $code',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFC04C1C).withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    final title = _trip['title']?.toString() ?? 'Paket Open Trip';
    final bureau = _trip['bureau'];
    final bureauName = bureau is Map
        ? (bureau['name']?.toString() ?? 'Biro Mitra')
        : (_trip['bureauName']?.toString() ?? 'Biro Mitra');
    final depart = _formatDate(_trip['departureDate'] ?? _trip['startDate']);
    final imageUrl = _resolveTripImageUrl();
    final priceEach = _participantCount > 0
        ? _totalPrice / _participantCount
        : _totalPrice;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rincian Pesanan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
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
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          headers: _authHeaders,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 50,
                            height: 50,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.landscape_outlined),
                          ),
                        )
                      : Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.landscape_outlined),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bureauName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            depart,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Jumlah Peserta', '$_participantCount Orang'),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Harga Tiket (${_participantCount}x)',
            _formatRupiah(_totalPrice),
            subtitle: '${_formatRupiah(priceEach)} x $_participantCount',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Biaya Layanan', 'Rp 0'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tagihan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                _formatRupiah(_totalPrice),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMidtransInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.account_balance_wallet_outlined,
                color: primaryColor, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pembayaran via Midtrans Snap',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Kamu dapat memilih Virtual Account (BCA, Mandiri, BNI, BRI), QRIS, GoPay, atau ShopeePay langsung di halaman pembayaran Midtrans.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ],
            ),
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
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              value,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ],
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
              style: TextStyle(
                fontSize: 11,
                color: Colors.black87.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ),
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
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  _formatRupiah(_totalPrice),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: _isCreatingPayment ? null : _payWithMidtrans,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isCreatingPayment
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      children: [
                        Text(
                          'Bayar Sekarang',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}