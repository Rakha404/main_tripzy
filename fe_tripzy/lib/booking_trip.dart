import 'package:flutter/material.dart';

import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/trip_service.dart';

typedef _JsonMap = Map<String, dynamic>;
typedef _StringMap = Map<String, String>;

class BookingTripPage extends StatefulWidget {
  const BookingTripPage({super.key});

  @override
  State<BookingTripPage> createState() => _BookingTripPageState();
}

class _BookingTripPageState extends State<BookingTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color backgroundColor = const Color(0xFFF5F7FA);
  final Color inputFillColor = const Color(0xFFF0F5F9);

  final AuthService _authService = AuthService();
  final TripService _tripService = TripService();
  final BookingService _bookingService = BookingService();
  final TextEditingController _notesController = TextEditingController();

  final List<TextEditingController> _nameControllers = [];
  final List<TextEditingController> _phoneControllers = [];

  bool _hasInit = false;
  bool _isSubmitting = false;
  _JsonMap _trip = {};
  _StringMap _authHeaders = {};
  List<_JsonMap> _pickupPoints = [];
  String? _selectedPickupId;

  int _participantCount = 1;
  int _maxSeats = 10;
  int _notesLength = 0;

  @override
  void initState() {
    super.initState();
    _ensureControllers(1);
    _notesController.addListener(() {
      if (mounted) {
        setState(() => _notesLength = _notesController.text.length);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInit) {
      _hasInit = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _trip = _JsonMap.from(args);
      }
      _setupFromTrip();
      _loadInitialData();
    }
  }

  void _setupFromTrip() {
    final seatsRaw = _trip['remainingSeats'] ??
        _trip['availableSeats'] ??
        _trip['capacity'] ??
        10;
    final parsedSeats = num.tryParse(seatsRaw.toString())?.toInt() ?? 10;
    _maxSeats = parsedSeats > 0 ? parsedSeats : 1;

    final rawPickups = _trip['pickupPoints'] ?? _trip['meetingPoints'];
    if (rawPickups is List) {
      _pickupPoints = rawPickups
          .where((e) => e is Map)
          .map((e) => _JsonMap.from(e as Map))
          .toList();
      if (_pickupPoints.isNotEmpty) {
        _selectedPickupId = _pickupPoints.first['id']?.toString();
      }
    }
  }

  Future<void> _loadInitialData() async {
    final headers = await _tripService.getAuthHeaders();
    if (mounted) setState(() => _authHeaders = headers);

    try {
      final me = await _authService.getMe();
      if (!mounted) return;
      final name = me['name']?.toString() ?? me['fullName']?.toString() ?? '';
      final phone =
          me['phone']?.toString() ?? me['phoneNumber']?.toString() ?? '';
      if (_nameControllers.isNotEmpty && _nameControllers[0].text.isEmpty) {
        _nameControllers[0].text = name;
      }
      if (_phoneControllers.isNotEmpty && _phoneControllers[0].text.isEmpty) {
        _phoneControllers[0].text = phone;
      }
      setState(() {});
    } catch (_) {}
  }

  void _ensureControllers(int count) {
    while (_nameControllers.length < count) {
      _nameControllers.add(TextEditingController());
      _phoneControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    for (final c in _nameControllers) {
      c.dispose();
    }
    for (final c in _phoneControllers) {
      c.dispose();
    }
    super.dispose();
  }

  int get _pricePerPerson =>
      num.tryParse(_trip['price']?.toString() ?? '0')?.toInt() ?? 0;

  int get _totalPrice => _pricePerPerson * _participantCount;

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
    final str = raw.toString();
    final dt = DateTime.tryParse(str);
    if (dt == null) return str.split('T').first;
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

  String? _resolveTripImageUrl() {
    final tripId = _trip['id']?.toString() ?? '';
    if (tripId.isEmpty) return null;

    final cover =
        _trip['coverImage'] ?? _trip['primaryImage'] ?? _trip['thumbnail'];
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

  Future<void> _submitBooking() async {
    final tripId = _trip['id']?.toString() ?? '';
    if (tripId.isEmpty) {
      _showSnack('ID trip tidak valid.');
      return;
    }

    final List<_JsonMap> passengers = [];
    for (int i = 0; i < _participantCount; i++) {
      final fullName = _nameControllers[i].text.trim();
      final phone = _phoneControllers[i].text.trim();
      if (fullName.isEmpty) {
        _showSnack('Nama lengkap Peserta ${i + 1} wajib diisi.');
        return;
      }
      final item = _JsonMap();
      item['fullName'] = fullName;
      if (phone.isNotEmpty) item['phone'] = phone;
      passengers.add(item);
    }

    setState(() => _isSubmitting = true);
    try {
      final created = await _bookingService.createBooking(
        tripId: tripId,
        participantCount: _participantCount,
        pickupPointId: _selectedPickupId,
        notes: _notesController.text,
        passengers: passengers,
      );

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/payment',
        arguments: {
          'booking': created,
          'trip': _trip,
          'participantCount': _participantCount,
          'totalPrice': _totalPrice,
          'pickupLabel': _selectedPickupLabel(),
        },
      );
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _selectedPickupLabel() {
    if (_selectedPickupId == null) return '-';
    for (final p in _pickupPoints) {
      if (p['id']?.toString() == _selectedPickupId) {
        return (p['name'] ?? p['location'] ?? '-').toString();
      }
    }
    return '-';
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
            _buildTripSummaryCard(),
            const SizedBox(height: 16),
            _buildParticipantCountCard(),
            if (_pickupPoints.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildPickupPointCard(),
            ],
            const SizedBox(height: 24),
            _buildSectionTitle(
              'Data Peserta ($_participantCount Orang)',
              'Dibutuhkan untuk validasi tiket resmi & proteksi asuransi.',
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
    );
  }

  Widget _buildTripSummaryCard() {
    final title = _trip['title']?.toString() ?? 'Paket Open Trip';
    final bureau = _trip['bureau'];
    final bureauName = bureau is Map
        ? (bureau['name']?.toString() ?? 'Biro Mitra')
        : (_trip['bureauName']?.toString() ?? 'Biro Mitra');
    final depart = _formatDate(_trip['departureDate'] ?? _trip['startDate']);
    final imageUrl = _resolveTripImageUrl();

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
            child: imageUrl != null
                ? Image.network(
                    imageUrl,
                    headers: _authHeaders,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 70,
                      height: 70,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.landscape_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Container(
                    width: 70,
                    height: 70,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.landscape_outlined,
                      color: Colors.grey,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: inputFillColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Open Trip',
                    style: TextStyle(
                      fontSize: 10,
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        bureauName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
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
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          depart,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.black87),
                        children: [
                          TextSpan(
                            text: _formatRupiah(_pricePerPerson),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const TextSpan(
                            text: ' /org',
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Sisa $_maxSeats kursi',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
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
                        if (_participantCount > 1) {
                          setState(() => _participantCount--);
                        }
                      },
                    ),
                    Text(
                      '$_participantCount',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: () {
                        if (_participantCount < _maxSeats) {
                          setState(() {
                            _participantCount++;
                            _ensureControllers(_participantCount);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Orang',
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const Spacer(),
              Text(
                'Maksimal $_maxSeats kursi',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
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
          _buildLabelWithAsterisk('Titik penjemputan', isRequired: false),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: inputFillColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedPickupId,
                isExpanded: true,
                items: _pickupPoints.map((p) {
                  final id = p['id']?.toString() ?? '';
                  final name =
                      (p['name'] ?? p['location'] ?? 'Titik Jemput').toString();
                  final time = p['time']?.toString();
                  return DropdownMenuItem<String>(
                    value: id,
                    child: Text(
                      time != null && time.isNotEmpty ? '$name • $time' : name,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedPickupId = value);
                },
              ),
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
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildParticipantForms() {
    return Column(
      children: List.generate(_participantCount, (index) {
        final i = index + 1;
        return Container(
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
                    backgroundColor:
                        i == 1 ? primaryColor : const Color(0xFFD4E6EC),
                    child: Text(
                      '$i',
                      style: TextStyle(
                        color: i == 1 ? Colors.white : primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Peserta $i',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  if (i == 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PEMESAN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(
                'Nama lengkap',
                true,
                controller: _nameControllers[index],
                hintText: 'Sesuai KTP / Paspor',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                i == 1 ? 'No. Handphone / WhatsApp' : 'No. Handphone',
                false,
                controller: _phoneControllers[index],
                hintText: 'Contoh: 081234567890',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTextField(
    String label,
    bool isRequired, {
    required TextEditingController controller,
    String? hintText,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithAsterisk(label, isRequired: isRequired),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            filled: true,
            fillColor: inputFillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabelWithAsterisk(String label, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        children: [
          TextSpan(text: label),
          if (isRequired)
            const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
          if (!isRequired)
            const TextSpan(
              text: ' (opsional)',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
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
              _buildLabelWithAsterisk('Catatan', isRequired: false),
              Text(
                '$_notesLength/500',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLength: 500,
            maxLines: 3,
            decoration: InputDecoration(
              counterText: '',
              hintText:
                  'Contoh: Mohon sediakan kursi baris depan / catatan kesehatan ringan',
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                height: 1.4,
              ),
              filled: true,
              fillColor: inputFillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostDetailsCard() {
    final title = _trip['title']?.toString() ?? 'Paket Open Trip';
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
            'Rincian Biaya',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$title (x$_participantCount org)',
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatRupiah(_totalPrice),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Biaya Layanan',
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),
              Text(
                'Gratis',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tagihan',
                style: TextStyle(
                  fontSize: 14,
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

  Widget _buildTimerWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: inputFillColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.timer_outlined, color: Colors.deepOrange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade800,
                  height: 1.4,
                ),
                children: const [
                  TextSpan(text: 'Selesaikan pembayaran maksimal '),
                  TextSpan(
                    text: '12 jam',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' setelah konfirmasi formulir. Pesanan akan otomatis dibatalkan jika melewati batas waktu.',
                  ),
                ],
              ),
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
              onPressed: _isSubmitting ? null : _submitBooking,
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
              child: _isSubmitting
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
                          'Lanjut Pembayaran',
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