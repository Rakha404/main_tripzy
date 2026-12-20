import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/chat_bot_fab.dart';
import 'components/custom_bottom_nav.dart';
import 'components/tripzy_app_bar.dart';
import 'services/booking_service.dart';
import 'services/trip_service.dart' hide JsonMap;

class MyTripPage extends StatefulWidget {
  const MyTripPage({super.key});

  @override
  State<MyTripPage> createState() => _MyTripPageState();
}

class _MyTripPageState extends State<MyTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color bgColor = const Color(0xFFF5F8FA);

  final BookingService _bookingService = BookingService();
  final TripService _tripService = TripService();

  // Filter tab: 0 = Semua, 1 = Menunggu Bayar, 2 = Aktif, 3 = Selesai, 4 = Dibatalkan
  int _selectedFilterIndex = 0;
  static const List<String?> _tabs = [
    null,
    'WAITING',
    'ACTIVE',
    'DONE',
    'CANCELLED',
  ];

  bool _isLoading = true;
  String? _errorMessage;
  JsonList _bookings = [];
  StringMap _authHeaders = {};

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final headers = await _tripService.getAuthHeaders();
    if (mounted) setState(() => _authHeaders = headers);
    await _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final tab = _tabs[_selectedFilterIndex];
      final list = await _bookingService.getMyBookings(tab: tab);
      if (!mounted) return;
      setState(() {
        _bookings = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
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
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _bookingStatus(JsonMap b) {
    return (b['status'] ?? b['paymentStatus'] ?? '').toString().toUpperCase();
  }

  bool _isWaiting(String status) {
    return status == 'WAITING' ||
        status == 'PENDING' ||
        status == 'UNPAID' ||
        status == 'WAITING_PAYMENT';
  }

  bool _isActive(String status) {
    return status == 'ACTIVE' ||
        status == 'PAID' ||
        status == 'CONFIRMED' ||
        status == 'SETTLEMENT';
  }

  bool _isCancelled(String status) {
    return status == 'CANCELLED' || status == 'CANCELED' || status == 'EXPIRED';
  }

  JsonMap _extractTrip(JsonMap booking) {
    final t = booking['trip'];
    if (t is Map) return JsonMap.from(t);
    return JsonMap();
  }

  String? _resolveTripImageUrl(JsonMap trip) {
    final tripId = trip['id']?.toString() ?? '';
    if (tripId.isEmpty) return null;

    final cover =
        trip['coverImage'] ?? trip['primaryImage'] ?? trip['thumbnail'];
    if (cover is Map && cover['id'] != null) {
      return _tripService.imageUrl(tripId, cover['id'].toString());
    }
    if (cover is String && cover.startsWith('http')) return cover;

    final images = trip['images'];
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      if (first is Map && first['id'] != null) {
        return _tripService.imageUrl(tripId, first['id'].toString());
      }
      if (first is String && first.startsWith('http')) return first;
    }
    return null;
  }

  String _extractPickupLabel(JsonMap booking) {
    final p = booking['pickupPoint'];
    if (p is Map) {
      return (p['name'] ?? p['location'] ?? '-').toString();
    }
    return (booking['pickupLocation'] ?? '-').toString();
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

  Future<void> _onCancelTap(JsonMap booking) async {
    final bookingId = booking['id']?.toString() ?? '';
    if (bookingId.isEmpty) return;

    JsonMap preview = {};
    try {
      preview = await _bookingService.getCancelPreview(bookingId);
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
      return;
    }

    if (!mounted) return;
    final canCancel = preview['canCancel'] != false;
    final refundAmount = num.tryParse(
          (preview['refundAmount'] ?? preview['refund'] ?? 0).toString(),
        ) ??
        0;
    final needsRefundAccount = refundAmount > 0 ||
        preview['requiresRefundAccount'] == true;
    final previewMessage = preview['message']?.toString() ??
        (canCancel
            ? (refundAmount > 0
                ? 'Estimasi refund: ${_formatRupiah(refundAmount)}. Wajib isi rekening tujuan refund.'
                : 'Pesanan ini akan dibatalkan dan kursi akan dilepas kembali.')
            : 'Pesanan ini sudah tidak dapat dibatalkan.');

    if (!canCancel) {
      _showSnack(previewMessage);
      return;
    }

    final reasonController = TextEditingController();
    final refundController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text(
            'Batalkan Pesanan?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  previewMessage,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Alasan pembatalan (opsional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                if (needsRefundAccount) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: refundController,
                    decoration: const InputDecoration(
                      labelText: 'Rekening Refund (Bank - No. Rekening - Nama)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Kembali'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              child: const Text(
                'Ya, Batalkan',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      reasonController.dispose();
      refundController.dispose();
      return;
    }

    if (needsRefundAccount && refundController.text.trim().isEmpty) {
      _showSnack('Rekening tujuan refund wajib diisi.');
      reasonController.dispose();
      refundController.dispose();
      return;
    }

    try {
      await _bookingService.cancelBooking(
        bookingId,
        reason: reasonController.text,
        refundAccount: needsRefundAccount ? refundController.text : null,
      );
      _showSnack('Pesanan berhasil dibatalkan.', isError: false);
      await _fetchBookings();
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      reasonController.dispose();
      refundController.dispose();
    }
  }

  void _openPayment(JsonMap booking) {
    final trip = _extractTrip(booking);
    final participantCount =
        num.tryParse((booking['participantCount'] ?? 1).toString())?.toInt() ??
            1;
    final totalPrice = num.tryParse(
          (booking['totalAmount'] ?? booking['totalPrice'] ?? 0).toString(),
        ) ??
        0;

    Navigator.pushNamed(
      context,
      '/payment',
      arguments: {
        'booking': booking,
        'trip': trip,
        'participantCount': participantCount,
        'totalPrice': totalPrice,
        'pickupLabel': _extractPickupLabel(booking),
      },
    ).then((_) => _fetchBookings());
  }

  void _openTicket(JsonMap booking) {
    final trip = _extractTrip(booking);
    final participantCount =
        num.tryParse((booking['participantCount'] ?? 1).toString())?.toInt() ??
            1;
    final totalPrice = num.tryParse(
          (booking['totalAmount'] ?? booking['totalPrice'] ?? 0).toString(),
        ) ??
        0;

    Navigator.pushNamed(
      context,
      '/payment_success',
      arguments: {
        'booking': booking,
        'trip': trip,
        'participantCount': participantCount,
        'totalPrice': totalPrice,
        'pickupLabel': _extractPickupLabel(booking),
        'paymentMethod':
            (booking['paymentMethod'] ?? booking['paymentType'] ?? 'Midtrans')
                .toString(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: const TripzyAppBar(
        showBackButton: true,
        showNotificationBadge: true,
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _fetchBookings,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Judul & Deskripsi
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pesanan Saya',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Kelola tiket dan riwayat petualangan Anda.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEBF5FA),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.headset_mic_outlined,
                            color: primaryColor,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Filter Chips
                  Container(
                    color: Colors.white,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          _buildFilterChip('Semua', 0),
                          _buildFilterChip('Menunggu Bayar', 1),
                          _buildFilterChip('Aktif', 2),
                          _buildFilterChip('Selesai', 3),
                          _buildFilterChip('Dibatalkan', 4),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildBodyContent(),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // CHATBOT FAB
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
      bottomNavigationBar: const CustomBottomNav(currentIndex: 3),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 36),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchBookings,
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    if (_bookings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada pesanan di tab ini',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Jelajahi open trip menarik dan mulai petualanganmu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _bookings.map((b) => _buildBookingCard(b)).toList(),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final bool isSelected = _selectedFilterIndex == index;

    return GestureDetector(
      onTap: () {
        if (_selectedFilterIndex == index) return;
        setState(() => _selectedFilterIndex = index);
        _fetchBookings();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(JsonMap booking) {
    final status = _bookingStatus(booking);
    final isWaiting = _isWaiting(status);
    final isActive = _isActive(status);
    final isCancelled = _isCancelled(status);

    final trip = _extractTrip(booking);
    final title = (trip['title'] ?? booking['tripTitle'] ?? 'Open Trip').toString();
    final bureau = trip['bureau'];
    final bureauName = bureau is Map
        ? (bureau['name'] ?? 'Biro Mitra').toString()
        : (trip['bureauName'] ?? 'Biro Mitra').toString();
    final departDate = _formatDate(trip['departureDate'] ?? trip['startDate']);
    final imageUrl = _resolveTripImageUrl(trip);

    final bookingCode =
        (booking['bookingCode'] ?? booking['code'] ?? booking['id'] ?? '-')
            .toString();
    final participantCount =
        num.tryParse((booking['participantCount'] ?? 1).toString())?.toInt() ??
            1;
    final totalPrice = num.tryParse(
          (booking['totalAmount'] ?? booking['totalPrice'] ?? 0).toString(),
        ) ??
        0;

    Color badgeBg = const Color(0xFFE0F2FE);
    Color badgeFg = const Color(0xFF0369A1);
    String badgeText = status.isEmpty ? 'PESANAN' : status;

    if (isWaiting) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeFg = const Color(0xFFB45309);
      badgeText = 'MENUNGGU BAYAR';
    } else if (isActive) {
      badgeBg = const Color(0xFFD1FAE5);
      badgeFg = const Color(0xFF047857);
      badgeText = 'LUNAS • SIAP BERANGKAT';
    } else if (status == 'DONE' || status == 'COMPLETED') {
      badgeBg = const Color(0xFFEBF5FA);
      badgeFg = primaryColor;
      badgeText = 'SELESAI';
    } else if (isCancelled) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeFg = const Color(0xFFB91C1C);
      badgeText = 'DIBATALKAN';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWaiting)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.hourglass_bottom,
                        size: 14,
                        color: Color(0xFFB45309),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Menunggu Pembayaran',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE68A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$participantCount Kursi Ditahan',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: badgeFg,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: bookingCode));
                        _showSnack('Kode booking disalin', isError: false);
                      },
                      child: Row(
                        children: [
                          Text(
                            bookingCode,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.copy_outlined,
                            size: 12,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.verified, size: 12, color: primaryColor),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  bureauName,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: imageUrl != null
                          ? Image.network(
                              imageUrl,
                              headers: _authHeaders,
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 52,
                                height: 52,
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.landscape_outlined,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : Container(
                              width: 52,
                              height: 52,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.landscape_outlined,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            departDate,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.people_outline,
                            size: 12,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$participantCount Peserta',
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
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL TAGIHAN ($participantCount PAX)',
                          style:
                              const TextStyle(fontSize: 9, color: Colors.grey),
                        ),
                        Text(
                          _formatRupiah(totalPrice),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (isWaiting) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton(
                            onPressed: () => _onCancelTap(booking),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFF3F4F6),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Batalkan',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: () => _openPayment(booking),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(
                              Icons.payment,
                              size: 16,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Bayar',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (isActive) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton(
                            onPressed: () => _onCancelTap(booking),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Batalkan',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () => _openTicket(booking),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Lihat E-Tiket',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}