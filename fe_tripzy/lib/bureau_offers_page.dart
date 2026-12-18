import 'package:file_picker/file_picker.dart';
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
  List<JsonMap> _vehicleTypes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _service.getIncomingTripRequests(),
        _service.getVehicleTypes(),
      ]);
      if (!mounted) return;
      setState(() {
        _requests = results[0];
        _vehicleTypes = results[1];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  void _showOfferDialog(JsonMap req) {
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final contactNameCtrl = TextEditingController();
    final contactPhoneCtrl = TextEditingController();
    final facilityInputCtrl = TextEditingController();

    String? selectedVehicleId = req['vehicleType']?['id']?.toString() ??
        req['vehicleTypeId']?.toString() ??
        (_vehicleTypes.isNotEmpty ? _vehicleTypes.first['id']?.toString() : null);
    final List<String> facilities = [];
    PlatformFile? rundownFile;
    bool isSending = false;

    final destName = req['destination'] is Map
        ? req['destination']['name'] ?? '-'
        : (req['destination'] ?? '-');
    final peopleCount = req['peopleCount'] ?? req['participantCount'] ?? 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: SingleChildScrollView(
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tujuan: $destName • $peopleCount Peserta • ${req['durationDays'] ?? '-'} Hari',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 16),

                // Tipe Kendaraan (Wajib UUID)
                DropdownButtonFormField<String>(
                  value: selectedVehicleId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Tipe Kendaraan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: _vehicleTypes.map((v) {
                    final name = v['name'] ?? '-';
                    final cap = v['capacity'] ?? v['maxCapacity'];
                    return DropdownMenuItem<String>(
                      value: v['id'].toString(),
                      child: Text(
                        cap != null ? '$name (Maks $cap org)' : '$name',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setModalState(() => selectedVehicleId = v),
                ),
                const SizedBox(height: 12),

                // Harga Per Orang (Wajib > 0)
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Harga Per Orang (Rp)',
                    hintText: 'Contoh: 550000',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Fasilitas (Wajib minimal 1 item)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: facilityInputCtrl,
                        decoration: InputDecoration(
                          labelText: 'Fasilitas (Min. 1)',
                          hintText: 'Contoh: Transportasi AC + BBM',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final text = facilityInputCtrl.text.trim();
                        if (text.isEmpty || facilities.length >= 20) return;
                        setModalState(() {
                          facilities.add(text);
                          facilityInputCtrl.clear();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'Tambah',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                if (facilities.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: facilities.asMap().entries.map((entry) {
                      return Chip(
                        label: Text(
                          entry.value,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onDeleted: () {
                          setModalState(() => facilities.removeAt(entry.key));
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),

                // Deskripsi (Min 10 karakter)
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi Penawaran (Min. 10 karakter)',
                    hintText: 'Jelaskan rute, jadwal, dan keunggulan paket...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // PIC / Kontak Penawaran
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: contactNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Nama PIC / Admin',
                          hintText: 'Contoh: Budi',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: contactPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'No. HP / WA',
                          hintText: '0812xxxxxxxx',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Rundown Opsional
                OutlinedButton.icon(
                  onPressed: () async {
                    final res = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['jpg', 'jpeg', 'png'],
                      withData: true,
                    );
                    if (res != null && res.files.isNotEmpty) {
                      setModalState(() => rundownFile = res.files.first);
                    }
                  },
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    rundownFile != null
                        ? 'Rundown: ${rundownFile!.name}'
                        : 'Unggah Gambar Rundown (Opsional)',
                    overflow: TextOverflow.ellipsis,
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
                            final price = double.tryParse(priceCtrl.text.trim());
                            final desc = descCtrl.text.trim();
                            final cName = contactNameCtrl.text.trim();
                            final cPhone = contactPhoneCtrl.text.trim();

                            if (selectedVehicleId == null ||
                                price == null ||
                                price <= 0 ||
                                facilities.isEmpty ||
                                desc.length < 10 ||
                                cName.length < 2 ||
                                cPhone.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Lengkapi kendaraan, harga, min. 1 fasilitas, deskripsi (min. 10 huruf), dan kontak PIC.',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            setModalState(() => isSending = true);
                            try {
                              await _service.sendTripOffer(
                                requestId: req['id'].toString(),
                                vehicleTypeId: selectedVehicleId!,
                                pricePerPerson: price,
                                facilities: facilities,
                                description: desc,
                                contactName: cName,
                                contactPhone: cPhone,
                                rundownFile: rundownFile,
                              );
                              if (!mounted) return;
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Penawaran berhasil dikirim ke wisatawan!',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              _loadData();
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSending
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Kirim Penawaran Sekarang',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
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
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: _loadData,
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
                      final destName = req['destination'] is Map
                          ? req['destination']['name'] ?? 'Destinasi Wisata'
                          : (req['destination'] ?? 'Destinasi Wisata');
                      final people =
                          req['peopleCount'] ?? req['participantCount'] ?? 1;
                      final hasOffered = req['hasOffered'] == true ||
                          req['myOffer'] != null;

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
                                    destName.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEBF5FA),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$people Orang • ${req['durationDays'] ?? '-'} Hari',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pemohon: ${user?['name'] ?? 'Wisatawan'} • Berangkat: ${req['startDate'] ?? '-'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            if (req['notes'] != null &&
                                req['notes'].toString().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                req['notes'].toString(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: hasOffered
                                    ? null
                                    : () => _showOfferDialog(req),
                                icon: Icon(
                                  hasOffered
                                      ? Icons.check_circle_outline
                                      : Icons.local_offer_outlined,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  hasOffered
                                      ? 'Penawaran Sudah Terkirim'
                                      : 'Tawarkan Paket Trip',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      hasOffered ? Colors.grey : accentColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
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