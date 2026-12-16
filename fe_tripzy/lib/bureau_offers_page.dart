import 'package:flutter/material.dart';
import 'services/bureau_operations_service.dart';

class BureauOffersPage extends StatefulWidget {
  const BureauOffersPage({super.key});

  @override
  State<BureauOffersPage> createState() => _BureauOffersPageState();
}

class _BureauOffersPageState extends State<BureauOffersPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final _service = BureauOperationsService();
  List<JsonMap> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getIncomingTripRequests();
      if (!mounted) return;
      setState(() {
        _requests = data;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _showOfferDialog(JsonMap req) {
    final priceCtrl = TextEditingController();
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
                'Kirim Penawaran Trip',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 4),
              Text(
                'Tujuan: ${req['destination'] ?? '-'} • ${req['participantCount'] ?? 1} Peserta',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga Penawaran Total / Per Orang (Rp)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Detail Paket & Fasilitas yang Ditawarkan',
                  hintText: 'Jelaskan jadwal, transportasi, dan fasilitas untuk wisatawan...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final price = int.tryParse(priceCtrl.text.trim());
                          if (price == null || msgCtrl.text.trim().isEmpty) return;

                          setModalState(() => isSending = true);
                          try {
                            await _service.sendTripOffer(
                              requestId: req['id'].toString(),
                              offeredPrice: price,
                              message: msgCtrl.text.trim(),
                            );
                            if (!mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Penawaran berhasil dikirim ke wisatawan!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _loadRequests();
                          } catch (e) {
                            setModalState(() => isSending = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isSending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Kirim Penawaran Sekarang',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Permintaan Trip Masuk',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _loadRequests,
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : _requests.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'Belum ada permintaan custom trip dari wisatawan.',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _requests.length,
                    itemBuilder: (ctx, i) {
                      final req = _requests[i];
                      final user = req['user'] as Map<String, dynamic>?;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    req['destination'] ?? 'Destinasi Wisata',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEBF5FA),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${req['participantCount'] ?? 1} Orang',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pemohon: ${user?['name'] ?? 'Wisatawan'} • Asal: ${user?['city'] ?? '-'}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                            if (req['notes'] != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                req['notes'],
                                style: const TextStyle(fontSize: 12, color: Colors.black87),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _showOfferDialog(req),
                                icon: const Icon(Icons.local_offer_outlined, size: 16, color: Colors.white),
                                label: const Text(
                                  'Tawarkan Paket Trip',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accentColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}