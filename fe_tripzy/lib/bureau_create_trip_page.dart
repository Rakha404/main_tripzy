import 'package:flutter/material.dart';
import 'services/bureau_operations_service.dart';

class BureauCreateTripPage extends StatefulWidget {
  const BureauCreateTripPage({super.key});

  @override
  State<BureauCreateTripPage> createState() => _BureauCreateTripPageState();
}

class _BureauCreateTripPageState extends State<BureauCreateTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color bgColor = const Color(0xFFF5F8FA);

  final _formKey = GlobalKey<FormState>();
  final _service = BureauOperationsService();

  final _titleCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _meetingPointCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _quotaCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _meetingPointCtrl.dispose();
    _priceCtrl.dispose();
    _quotaCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? now.add(const Duration(days: 3)) : (_startDate ?? now.add(const Duration(days: 5))),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Pilih tanggal';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal berangkat dan pulang wajib dipilih'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _service.createTrip(
        title: _titleCtrl.text.trim(),
        destination: _destinationCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        price: int.parse(_priceCtrl.text.trim()),
        quota: int.parse(_quotaCtrl.text.trim()),
        startDate: _formatDate(_startDate),
        endDate: _formatDate(_endDate),
        meetingPoint: _meetingPointCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paket Open Trip berhasil diterbitkan!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
          'Buat Paket Open Trip',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField(_titleCtrl, 'Judul Paket Trip', 'Contoh: Open Trip Bromo Sunrise 2D1N'),
                _buildField(_destinationCtrl, 'Destinasi Utama', 'Contoh: Gunung Bromo, Jawa Timur'),
                _buildField(_meetingPointCtrl, 'Titik Kumpul (Meeting Point)', 'Contoh: Stasiun Malang / Terminal Bungurasih'),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        _priceCtrl,
                        'Harga / Orang (Rp)',
                        '550000',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        _quotaCtrl,
                        'Kuota Peserta',
                        '15',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _buildDateTile('Tanggal Berangkat', _startDate, () => _pickDate(true))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDateTile('Tanggal Pulang', _endDate, () => _pickDate(false))),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(
                  _descriptionCtrl,
                  'Itinerary & Fasilitas Termasuk',
                  'Tuliskan jadwal perjalanan, fasilitas yang didapat, dan catatan peserta...',
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            'Terbitkan Paket Trip',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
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

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            maxLines: maxLines,
            keyboardType: keyboardType,
            validator: (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime? date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: primaryColor),
                const SizedBox(width: 8),
                Text(
                  _formatDate(date),
                  style: TextStyle(
                    fontSize: 12,
                    color: date == null ? Colors.grey : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}