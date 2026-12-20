import 'package:flutter/material.dart';

import 'services/trip_service.dart';

class DetailTripPage extends StatefulWidget {
  const DetailTripPage({super.key});

  @override
  State<DetailTripPage> createState() => _DetailTripPageState();
}

class _DetailTripPageState extends State<DetailTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFF47B20);
  final Color bgLight = const Color(0xFFF8F9FA);

  final TripService _tripService = TripService();
  final PageController _imagePageController = PageController();

  bool _hasLoaded = false;
  bool _isLoading = true;
  bool _isDescriptionExpanded = false;
  int _currentImageIndex = 0;
  String? _error;
  String? _tripId;
  Map<String, dynamic>? _trip;
  Map<String, String> _authHeaders = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoaded) {
      _hasLoaded = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.isNotEmpty) {
        _tripId = args;
      } else if (args is Map && args['id'] != null) {
        _tripId = args['id'].toString();
      }
      _loadDetail();
    }
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    if (_tripId == null || _tripId!.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'ID trip tidak ditemukan.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final headers = await _tripService.getAuthHeaders();
      final detail = await _tripService.getTripDetail(_tripId!);
      if (!mounted) return;
      setState(() {
        _authHeaders = headers;
        _trip = detail;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '0')?.toInt() ?? 0;
    final str = number.toString();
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
    if (str.isEmpty) return '-';
    final dt = DateTime.tryParse(str);
    if (dt == null) return str.split('T').first;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  List<String> _getImageUrls(Map<String, dynamic> trip) {
    final id = trip['id']?.toString() ?? _tripId ?? '';
    final List<String> urls = [];
    final images = trip['images'];
    if (images is List) {
      for (final img in images) {
        if (img is Map && img['id'] != null && id.isNotEmpty) {
          urls.add(_tripService.imageUrl(id, img['id'].toString()));
        } else if (img is String && img.startsWith('http')) {
          urls.add(img);
        }
      }
    }
    if (urls.isEmpty) {
      final cover = trip['coverImage'] ?? trip['primaryImage'] ?? trip['thumbnail'];
      if (cover is Map && cover['id'] != null && id.isNotEmpty) {
        urls.add(_tripService.imageUrl(id, cover['id'].toString()));
      } else if (cover is String && cover.startsWith('http')) {
        urls.add(cover);
      }
    }
    return urls;
  }

  List<String> _extractStringList(dynamic raw) {
    if (raw is List) {
      return raw
          .map((e) {
            if (e is Map) {
              return (e['name'] ?? e['title'] ?? e['label'] ?? e['description'] ?? '')
                  .toString();
            }
            return e.toString();
          })
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return raw
          .split(RegExp(r'[\n,]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return [];
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'TR';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgLight,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _trip == null) {
      return Scaffold(
        backgroundColor: bgLight,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 12),
                Text(
                  _error ?? 'Data trip tidak tersedia.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadDetail,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final trip = _trip!;
    final imageUrls = _getImageUrls(trip);
    final benefits = _extractStringList(
      trip['benefits'] ?? trip['facilities'] ?? trip['inclusions'],
    );
    final pickupRaw = trip['pickupPoints'] ?? trip['meetingPoints'];
    final rundownRaw = trip['itineraries'] ?? trip['rundown'] ?? trip['schedule'];
    final vehicle = trip['vehicle'] ?? trip['transport'] ?? trip['transportation'];
    final accommodation = trip['accommodation'] ?? trip['lodging'] ?? trip['hotel'];

    return Scaffold(
      backgroundColor: bgLight,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(imageUrls),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTags(trip),
                  const SizedBox(height: 12),
                  _buildTitleSection(trip),
                  const SizedBox(height: 16),
                  _buildOrganizerCard(trip),
                  const SizedBox(height: 16),
                  _buildGridInfo(trip),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Deskripsi'),
                  _buildDescription(trip),
                  if (rundownRaw != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Rundown Perjalanan'),
                    _buildRundown(rundownRaw),
                  ],
                  if (benefits.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Benefit yang Didapat'),
                    _buildBenefits(benefits),
                  ],
                  if (pickupRaw != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Titik Penjemputan'),
                    _buildPickupPoints(pickupRaw),
                  ],
                  if (vehicle != null && vehicle.toString().isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Kendaraan Perjalanan'),
                    _buildTransport(vehicle),
                  ],
                  if (accommodation != null && accommodation.toString().isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Penginapan Transit'),
                    _buildAccommodation(accommodation),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(trip),
    );
  }

  Widget _buildSliverAppBar(List<String> imageUrls) {
    return SliverAppBar(
      expandedHeight: 250.0,
      pinned: true,
      backgroundColor: primaryColor,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrls.isNotEmpty)
              PageView.builder(
                controller: _imagePageController,
                itemCount: imageUrls.length,
                onPageChanged: (index) {
                  setState(() => _currentImageIndex = index);
                },
                itemBuilder: (context, index) {
                  return Image.network(
                    imageUrls[index],
                    headers: _authHeaders,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(
                          Icons.landscape_outlined,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                },
              )
            else
              Container(
                color: Colors.grey.shade300,
                child: const Center(
                  child: Icon(
                    Icons.landscape_outlined,
                    size: 56,
                    color: Colors.grey,
                  ),
                ),
              ),
            if (imageUrls.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    imageUrls.length,
                    (i) => _buildDot(i == _currentImageIndex),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: isActive ? 12 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildTags(Map<String, dynamic> trip) {
    final List<String> tags = [];
    final categories = trip['categories'];
    if (categories is List) {
      for (final c in categories) {
        if (c is Map && c['name'] != null) {
          tags.add(c['name'].toString());
        } else if (c is String) {
          tags.add(c);
        }
      }
    }
    final category = trip['category'];
    if (tags.isEmpty && category is Map && category['name'] != null) {
      tags.add(category['name'].toString());
    }
    if (tags.isEmpty) {
      tags.add('Open Trip');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: tags.map(_buildTagChip).toList(),
    );
  }

  Widget _buildTagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTitleSection(Map<String, dynamic> trip) {
    final title = trip['title']?.toString() ?? 'Paket Open Trip';
    final rating = trip['rating']?.toString() ?? 'Baru';
    final reviewCount = trip['reviewCount'] ?? trip['reviewsCount'] ?? 0;

    final destination = trip['destination'];
    final destName = destination is Map
        ? (destination['name']?.toString() ?? '')
        : (trip['destinationName']?.toString() ?? '');
    final province = destination is Map
        ? (destination['province']?.toString() ?? '')
        : (trip['province']?.toString() ?? '');
    final locationLabel = [destName, province]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  rating,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  ' • ($reviewCount ulasan)',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            if (locationLabel.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.grey,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    locationLabel,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrganizerCard(Map<String, dynamic> trip) {
    final bureau = trip['bureau'];
    final bureauName = bureau is Map
        ? (bureau['name']?.toString() ?? 'Biro Mitra')
        : (trip['bureauName']?.toString() ?? 'Biro Mitra');
    final isVerified = bureau is Map
        ? (bureau['status']?.toString().toUpperCase() == 'VERIFIED' ||
            bureau['isVerified'] == true)
        : true;
    final bureauRating = bureau is Map ? bureau['rating']?.toString() : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: primaryColor,
            radius: 20,
            child: Text(
              _getInitials(bureauName),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        bureauName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, color: Colors.green, size: 10),
                            SizedBox(width: 2),
                            Text(
                              'Legal',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  bureauRating != null
                      ? 'Rating $bureauRating • Mitra Terverifikasi'
                      : 'Mitra Resmi Tripzy',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridInfo(Map<String, dynamic> trip) {
    final departDate = _formatDate(trip['departureDate'] ?? trip['startDate']);
    final returnDate = _formatDate(trip['returnDate'] ?? trip['endDate']);
    final dateRange = returnDate != '-' ? '$departDate - $returnDate' : departDate;
    final duration = trip['duration']?.toString() ??
        (trip['durationDays'] != null ? '${trip['durationDays']} Hari' : 'Open Trip');
    final departTime = trip['departureTime']?.toString() ?? '-';
    final meetingTime = trip['meetingTime']?.toString();

    final capacity = trip['capacity'] ?? trip['maxParticipants'] ?? trip['quota'];
    final remaining = trip['remainingSeats'] ?? trip['availableSeats'] ?? capacity;
    final seatText = remaining != null ? 'Sisa $remaining kursi' : 'Tersedia';
    final capacityText = capacity != null ? 'Dari $capacity peserta' : 'Kuota terbatas';

    final deadline = _formatDate(
      trip['registrationDeadline'] ?? trip['bookingDeadline'] ?? trip['deadline'],
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGridItem(
                Icons.calendar_today_outlined,
                'TANGGAL BERANGKAT - PULANG',
                dateRange,
                duration,
                primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGridItem(
                Icons.access_time,
                'JAM BERANGKAT',
                departTime,
                meetingTime != null ? 'Kumpul $meetingTime' : 'Sesuai jadwal',
                primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildGridItem(
                Icons.person_outline,
                'SISA KUOTA',
                seatText,
                capacityText,
                accentColor,
                true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGridItem(
                Icons.hourglass_bottom,
                'BATAS PENDAFTARAN',
                deadline,
                deadline != '-' ? 'Sebelum keberangkatan' : 'Selama kuota tersedia',
                Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem(
    IconData icon,
    String title,
    String value,
    String subtitle,
    Color color, [
    bool isBadge = false,
  ]) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 18),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          isBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildDescription(Map<String, dynamic> trip) {
    final desc = trip['description']?.toString().trim() ??
        'Belum ada deskripsi untuk trip ini.';
    final isLong = desc.length > 180;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            desc,
            maxLines: _isDescriptionExpanded ? null : 4,
            overflow: _isDescriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isDescriptionExpanded = !_isDescriptionExpanded;
                });
              },
              child: Text(
                _isDescriptionExpanded ? 'Sembunyikan' : 'Baca Selengkapnya',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRundown(dynamic rundownRaw) {
    if (rundownRaw is String) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          rundownRaw,
          style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.5),
        ),
      );
    }

    if (rundownRaw is List && rundownRaw.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(rundownRaw.length, (i) {
          final item = rundownRaw[i];
          final isLast = i == rundownRaw.length - 1;
          if (item is Map) {
            final title = (item['title'] ?? 'Hari ${item['day'] ?? i + 1}').toString();
            final desc = (item['description'] ?? item['activity'] ?? '').toString();
            return _buildTimelineItem('${i + 1}', title, desc, !isLast);
          }
          return _buildTimelineItem('${i + 1}', 'Agenda ${i + 1}', item.toString(), !isLast);
        }),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildTimelineItem(
    String number,
    String title,
    String desc,
    bool hasLine,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: primaryColor,
              child: Text(
                number,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            if (hasLine)
              Container(
                width: 2,
                height: 50,
                color: Colors.grey.shade300,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBenefits(List<String> benefits) {
    return Column(
      children: benefits.map((b) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  b,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPickupPoints(dynamic pickupRaw) {
    if (pickupRaw is String) {
      return _buildPickupCard(
        Icons.location_on_outlined,
        pickupRaw,
        'Titik kumpul peserta',
        'Sesuai jadwal',
      );
    }

    if (pickupRaw is List && pickupRaw.isNotEmpty) {
      return Column(
        children: pickupRaw.map((p) {
          if (p is Map) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildPickupCard(
                Icons.location_on_outlined,
                (p['name'] ?? p['location'] ?? 'Titik Jemput').toString(),
                (p['address'] ?? p['note'] ?? '').toString(),
                (p['time'] ?? 'Sesuai jadwal').toString(),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPickupCard(
              Icons.location_on_outlined,
              p.toString(),
              'Titik kumpul peserta',
              'Sesuai jadwal',
            ),
          );
        }).toList(),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildPickupCard(
    IconData icon,
    String title,
    String subtitle,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFEBF4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransport(dynamic vehicle) {
    final name = vehicle is Map
        ? (vehicle['name'] ?? vehicle['type'] ?? 'Armada Wisata').toString()
        : vehicle.toString();
    final desc = vehicle is Map ? (vehicle['description'] ?? '').toString() : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.directions_bus_outlined, color: primaryColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccommodation(dynamic accommodation) {
    final name = accommodation is Map
        ? (accommodation['name'] ?? 'Penginapan Transit').toString()
        : accommodation.toString();
    final desc = accommodation is Map
        ? (accommodation['description'] ?? '').toString()
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.hotel_outlined, color: primaryColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Map<String, dynamic> trip) {
    final price = _formatRupiah(trip['price']);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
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
                  'Mulai dari',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black87),
                    children: [
                      TextSpan(
                        text: price,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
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
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/booking_trip',
                  arguments: trip,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Booking',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}