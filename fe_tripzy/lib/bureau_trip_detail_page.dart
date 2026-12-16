import 'package:flutter/material.dart';
import 'services/bureau_operations_service.dart';

class BureauTripDetailPage extends StatefulWidget {
  final JsonMap trip;

  const BureauTripDetailPage({super.key, required this.trip});

  @override
  State<BureauTripDetailPage> createState() => _BureauTripDetailPageState();
}

class _BureauTripDetailPageState extends State<BureauTripDetailPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final _service = BureauOperationsService();
  List<JsonMap> _participants = [];
  bool _isLoading = true;

  String get _tripId => widget.trip['id'].toString();

  @override
  void initState() {
    super.initState();
    _loadParticipants();
  }

  Future<void> _loadParticipants() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getTripParticipants(_tripId);
      if (!mounted) return;
      setState(() {
        _participants = data;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCheckIn(JsonMap p) async {
    final bookingId = (p['bookingId'] ?? p['booking']?['id'] ?? '').toString();
    final participantId = p['id'].toString();

    if (bookingId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID Booking peserta tidak ditemukan'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await _service.checkInParticipant(
        bookingId: bookingId,
        participantId: participantId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${p['name'] ?? 'Peserta'} berhasil check-in!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadParticipants();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  void _showBroadcastSheet() {
    final msgCtrl = TextEditingController();
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Broadcast Info ke Peserta Trip',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pesan akan dikirim ke seluruh peserta yang terdaftar pada trip ini.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Contoh: Kumpul di titik temu pukul 23.30 WIB ya...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: isSending
                      ? null
                      : () async {
                          final text = msgCtrl.text.trim();
                          if (text.isEmpty) return;
                          setModalState(() => isSending = true);
                          try {
                            await _service.sendTripBroadcast(
                              tripId: _tripId,
                              message: text,
                            );
                            if (!mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Broadcast berhasil dikirim!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            setModalState(() => isSending = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.campaign_outlined, color: Colors.white),
                  label: Text(
                    isSending ? 'Mengirim...' : 'Kirim Broadcast',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final checkedInCount = _participants
        .where((p) => p['isCheckedIn'] == true || p['checkedInAt'] != null)
        .length;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Kelola Peserta & Check-in',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Broadcast Peserta',
            onPressed: _showBroadcastSheet,
            icon: Icon(Icons.campaign_outlined, color: primaryColor),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _loadParticipants,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Paket Trip
              Container(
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
                      trip['title'] ?? 'Paket Open Trip',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trip['destination'] ?? '-'} • Meeting Point: ${trip['meetingPoint'] ?? '-'}',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildBadge(
                          'Peserta: ${_participants.length} / ${trip['quota'] ?? 0}',
                          const Color(0xFFEBF5FA),
                          primaryColor,
                        ),
                        const SizedBox(width: 8),
                        _buildBadge(
                          'Hadir: $checkedInCount',
                          const Color(0xFFF0FDF4),
                          Colors.green.shade700,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'DAFTAR PESERTA TERDAFTAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),

              if (_isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: primaryColor),
                  ),
                )
              else if (_participants.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: const Center(
                    child: Text(
                      'Belum ada peserta yang mendaftar di trip ini.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _participants.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final p = _participants[i];
                    final isCheckedIn =
                        p['isCheckedIn'] == true || p['checkedInAt'] != null;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isCheckedIn
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFEBF5FA),
                            child: Icon(
                              isCheckedIn ? Icons.check : Icons.person_outline,
                              color: isCheckedIn ? Colors.green : primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p['name'] ?? p['fullName'] ?? 'Peserta',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p['phone'] ?? p['phoneNumber'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isCheckedIn)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Sudah Hadir',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            )
                          else
                            ElevatedButton(
                              onPressed: () => _handleCheckIn(p),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Check-in',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}