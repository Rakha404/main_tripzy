import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'services/bureau_operations_service.dart';

class BureauCreateTripPage extends StatefulWidget {
  final JsonMap? initialTrip;

  const BureauCreateTripPage({super.key, this.initialTrip});

  @override
  State<BureauCreateTripPage> createState() => _BureauCreateTripPageState();
}

class _BureauCreateTripPageState extends State<BureauCreateTripPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final _formKey = GlobalKey<FormState>();
  final _service = BureauOperationsService();

  bool get _isEditMode => widget.initialTrip != null;
  String? get _tripId => widget.initialTrip?['id']?.toString();
  String _currentStatus = 'DRAFT';

  // Master Data
  bool _isLoadingMaster = true;
  List<JsonMap> _destinations = [];
  List<JsonMap> _categories = [];
  List<JsonMap> _vehicleTypes = [];

  // Pilihan Relasi
  String? _selectedDestinationId;
  String? _selectedVehicleTypeId;
  final List<String> _selectedCategoryIds = [];

  // Field Utama
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _accommodationNameCtrl = TextEditingController();
  final _accommodationDetailCtrl = TextEditingController();

  // Tanggal & Jam
  DateTime? _departureDate;
  DateTime? _returnDate;
  TimeOfDay? _departureTime;
  DateTime? _regOpenDate;
  DateTime? _regCloseDate;

  // Titik Jemput / Turun
  final List<_PickupPointFormItem> _pickupPoints = [
    _PickupPointFormItem(type: 'PICKUP'),
  ];

  // Benefit
  final _benefitInputCtrl = TextEditingController();
  final List<String> _benefits = [];

  // Foto Lama (saat Edit) & Foto Baru
  List<JsonMap> _existingImages = [];
  final List<PlatformFile> _galleryPhotos = [];
  final List<PlatformFile> _rundownPhotos = [];
  final List<PlatformFile> _vehiclePhotos = [];
  final List<PlatformFile> _accommodationPhotos = [];

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initPage();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _priceCtrl.dispose();
    _capacityCtrl.dispose();
    _accommodationNameCtrl.dispose();
    _accommodationDetailCtrl.dispose();
    _benefitInputCtrl.dispose();
    for (final p in _pickupPoints) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _initPage() async {
    try {
      final results = await Future.wait([
        _service.getDestinations(),
        _service.getCategories(),
        _service.getVehicleTypes(),
      ]);

      JsonMap? detail;
      if (_isEditMode && _tripId != null) {
        detail = await _service.getMyTripDetail(_tripId!);
      }

      if (!mounted) return;
      setState(() {
        _destinations = results[0];
        _categories = results[1];
        _vehicleTypes = results[2];

        if (detail != null) {
          _populateForm(detail);
        } else if (widget.initialTrip != null) {
          _populateForm(widget.initialTrip!);
        }

        _isLoadingMaster = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMaster = false);
      _showSnack(e.toString(), isError: true);
    }
  }

  DateTime? _parseDate(dynamic val) {
    if (val == null) return null;
    final str = val.toString().split('T').first;
    return DateTime.tryParse(str);
  }

  TimeOfDay? _parseTime(dynamic val) {
    if (val == null) return null;
    final parts = val.toString().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  void _populateForm(JsonMap trip) {
    _currentStatus = trip['status']?.toString() ?? 'DRAFT';
    _titleCtrl.text = trip['title']?.toString() ?? '';
    _descriptionCtrl.text = trip['description']?.toString() ?? '';

    final priceNum = num.tryParse(trip['price']?.toString() ?? '');
    if (priceNum != null) {
      _priceCtrl.text = priceNum == priceNum.roundToDouble()
          ? priceNum.toInt().toString()
          : priceNum.toString();
    }
    _capacityCtrl.text = trip['capacity']?.toString() ?? '';
    _accommodationNameCtrl.text = trip['accommodationName']?.toString() ?? '';
    _accommodationDetailCtrl.text =
        trip['accommodationDetail']?.toString() ?? '';

    _selectedDestinationId = trip['destinationId']?.toString() ??
        (trip['destination'] is Map
            ? trip['destination']['id']?.toString()
            : null);

    _selectedVehicleTypeId = trip['vehicleTypeId']?.toString() ??
        (trip['vehicleType'] is Map
            ? trip['vehicleType']['id']?.toString()
            : null);

    _selectedCategoryIds.clear();
    if (trip['categories'] is List) {
      for (final c in (trip['categories'] as List)) {
        if (c is Map && c['id'] != null) {
          _selectedCategoryIds.add(c['id'].toString());
        } else if (c != null) {
          _selectedCategoryIds.add(c.toString());
        }
      }
    } else if (trip['categoryIds'] is List) {
      for (final id in (trip['categoryIds'] as List)) {
        _selectedCategoryIds.add(id.toString());
      }
    }

    _departureDate = _parseDate(trip['departureDate']);
    _returnDate = _parseDate(trip['returnDate']);
    _departureTime = _parseTime(trip['departureTime']);
    _regOpenDate = _parseDate(trip['registrationOpenDate']);
    _regCloseDate = _parseDate(trip['registrationCloseDate']);

    if (trip['pickupPoints'] is List &&
        (trip['pickupPoints'] as List).isNotEmpty) {
      for (final p in _pickupPoints) {
        p.dispose();
      }
      _pickupPoints.clear();
      for (final raw in (trip['pickupPoints'] as List)) {
        if (raw is Map) {
          final item = _PickupPointFormItem(
            id: raw['id']?.toString(),
            type: raw['type']?.toString() ?? 'PICKUP',
          );
          item.nameCtrl.text = raw['name']?.toString() ?? '';
          item.addressCtrl.text = raw['address']?.toString() ?? '';
          item.mapUrlCtrl.text = raw['mapUrl']?.toString() ?? '';
          item.pickupTime = _parseTime(raw['pickupTime']);
          _pickupPoints.add(item);
        }
      }
    }

    _benefits.clear();
    if (trip['benefits'] is List) {
      for (final b in (trip['benefits'] as List)) {
        if (b is Map && b['label'] != null) {
          _benefits.add(b['label'].toString());
        } else if (b is Map && b['name'] != null) {
          _benefits.add(b['name'].toString());
        } else if (b != null) {
          _benefits.add(b.toString());
        }
      }
    }

    _existingImages = [];
    if (trip['images'] is List) {
      _existingImages = (trip['images'] as List)
          .whereType()
          .map((e) => JsonMap.from(e))
          .toList();
    }
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _pickTime({
    required TimeOfDay? initial,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial ?? const TimeOfDay(hour: 7, minute: 0),
    );
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _pickFiles(List<PlatformFile> target, int maxCount) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      allowMultiple: maxCount > 1,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    setState(() {
      target.addAll(result.files);
      if (target.length > maxCount) {
        target.removeRange(maxCount, target.length);
      }
    });
  }

  Future<void> _deleteExistingImage(JsonMap img) async {
    final imageId = img['id']?.toString();
    if (_tripId == null || imageId == null) return;
    try {
      await _service.removeTripImage(tripId: _tripId!, imageId: imageId);
      if (!mounted) return;
      setState(() {
        _existingImages.removeWhere((e) => e['id']?.toString() == imageId);
      });
      _showSnack('Foto berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString(), isError: true);
    }
  }

  void _addBenefit() {
    final text = _benefitInputCtrl.text.trim();
    if (text.isEmpty) return;
    if (_benefits.length >= 20) {
      _showSnack('Maksimal 20 benefit', isError: true);
      return;
    }
    setState(() {
      _benefits.add(text);
      _benefitInputCtrl.clear();
    });
  }

  void _toggleCategory(String id) {
    setState(() {
      if (_selectedCategoryIds.contains(id)) {
        _selectedCategoryIds.remove(id);
      } else {
        if (_selectedCategoryIds.length >= 2) {
          _showSnack('Pilih maksimal 2 kategori', isError: true);
          return;
        }
        _selectedCategoryIds.add(id);
      }
    });
  }

  int _countImagesByType(String type) {
    final existingCount = _existingImages
        .where((e) => (e['imageType'] ?? e['type']) == type)
        .length;
    if (type == 'GALLERY') return existingCount + _galleryPhotos.length;
    if (type == 'RUNDOWN') return existingCount + _rundownPhotos.length;
    return existingCount;
  }

  Future<void> _submit(String targetStatus) async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDestinationId == null) {
      _showSnack('Destinasi harus dipilih', isError: true);
      return;
    }
    if (_selectedVehicleTypeId == null) {
      _showSnack('Tipe kendaraan harus dipilih', isError: true);
      return;
    }
    if (_selectedCategoryIds.isEmpty) {
      _showSnack('Pilih minimal 1 kategori', isError: true);
      return;
    }
    if (_departureDate == null ||
        _returnDate == null ||
        _regOpenDate == null ||
        _regCloseDate == null) {
      _showSnack('Semua tanggal perjalanan & pendaftaran wajib diisi', isError: true);
      return;
    }

    final validPickups = _pickupPoints
        .where((p) => p.nameCtrl.text.trim().isNotEmpty)
        .map((p) => p.toJson(_formatTime))
        .toList();

    if (targetStatus == 'PUBLISHED') {
      if (!validPickups.any((p) => p['type'] == 'PICKUP')) {
        _showSnack(
          'Untuk menerbitkan trip, wajib mengisi minimal 1 titik jemput (PICKUP)',
          isError: true,
        );
        return;
      }
      if (_countImagesByType('GALLERY') == 0) {
        _showSnack(
          'Untuk menerbitkan trip, wajib mengunggah minimal 1 Foto Galeri Trip',
          isError: true,
        );
        return;
      }
      if (_countImagesByType('RUNDOWN') == 0) {
        _showSnack(
          'Untuk menerbitkan trip, wajib mengunggah minimal 1 Foto Rundown Perjalanan',
          isError: true,
        );
        return;
      }
    }

    final payload = <String, dynamic>{
      if (!_isEditMode) 'status': targetStatus,
      'destinationId': _selectedDestinationId,
      'vehicleTypeId': _selectedVehicleTypeId,
      'categoryIds': _selectedCategoryIds,
      'title': _titleCtrl.text.trim(),
      if (_descriptionCtrl.text.trim().isNotEmpty)
        'description': _descriptionCtrl.text.trim(),
      'price': double.parse(_priceCtrl.text.trim()),
      'capacity': int.parse(_capacityCtrl.text.trim()),
      'departureDate': _formatDate(_departureDate!),
      'returnDate': _formatDate(_returnDate!),
      if (_departureTime != null) 'departureTime': _formatTime(_departureTime!),
      'registrationOpenDate': _formatDate(_regOpenDate!),
      'registrationCloseDate': _formatDate(_regCloseDate!),
      if (_accommodationNameCtrl.text.trim().isNotEmpty)
        'accommodationName': _accommodationNameCtrl.text.trim(),
      if (_accommodationDetailCtrl.text.trim().isNotEmpty)
        'accommodationDetail': _accommodationDetailCtrl.text.trim(),
      'pickupPoints': validPickups,
      'benefits': _benefits,
    };

    setState(() => _isSubmitting = true);
    try {
      if (_isEditMode && _tripId != null) {
        await _service.updateTrip(tripId: _tripId!, payload: payload);

        if (_galleryPhotos.isNotEmpty) {
          await _service.addTripImages(
            tripId: _tripId!,
            imageType: 'GALLERY',
            files: _galleryPhotos,
          );
        }
        if (_rundownPhotos.isNotEmpty) {
          await _service.addTripImages(
            tripId: _tripId!,
            imageType: 'RUNDOWN',
            files: _rundownPhotos,
          );
        }
        if (_vehiclePhotos.isNotEmpty) {
          await _service.addTripImages(
            tripId: _tripId!,
            imageType: 'VEHICLE',
            files: _vehiclePhotos,
          );
        }
        if (_accommodationPhotos.isNotEmpty) {
          await _service.addTripImages(
            tripId: _tripId!,
            imageType: 'ACCOMMODATION',
            files: _accommodationPhotos,
          );
        }

        if (_currentStatus == 'DRAFT' && targetStatus == 'PUBLISHED') {
          await _service.publishTrip(_tripId!);
        }

        if (!mounted) return;
        _showSnack(
          targetStatus == 'PUBLISHED'
              ? 'Perubahan disimpan & trip berhasil diterbitkan!'
              : 'Perubahan draft berhasil disimpan!',
        );
      } else {
        await _service.createTrip(
          payload: payload,
          gallery: _galleryPhotos,
          rundown: _rundownPhotos,
          vehicle: _vehiclePhotos,
          accommodation: _accommodationPhotos,
        );
        if (!mounted) return;
        _showSnack(
          targetStatus == 'PUBLISHED'
              ? 'Paket trip berhasil diterbitkan!'
              : 'Draft paket trip berhasil disimpan!',
        );
      }

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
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
        title: Text(
          _isEditMode ? 'Edit Paket Open Trip' : 'Buat Paket Open Trip',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: _isLoadingMaster
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Informasi Dasar & Master Data
                    _buildSection(
                      title: '1. Informasi Utama Trip',
                      children: [
                        _buildTextField(
                          controller: _titleCtrl,
                          label: 'Judul Paket Trip',
                          hint: 'Contoh: Open Trip Bromo Sunrise 2H1M',
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Judul trip wajib diisi';
                            }
                            if (v.trim().length > 150) {
                              return 'Maksimal 150 karakter';
                            }
                            return null;
                          },
                        ),
                        _buildDropdown(
                          label: 'Destinasi',
                          value: _selectedDestinationId,
                          hint: 'Pilih destinasi tujuan',
                          items: _destinations.map((d) {
                            final name = d['name'] ?? '-';
                            final prov = d['province'] ?? '';
                            return DropdownMenuItem<String>(
                              value: d['id'].toString(),
                              child: Text(
                                prov.toString().isNotEmpty
                                    ? '$name ($prov)'
                                    : '$name',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (v) =>
                              setState(() => _selectedDestinationId = v),
                        ),
                        _buildDropdown(
                          label: 'Tipe Kendaraan',
                          value: _selectedVehicleTypeId,
                          hint: 'Pilih kendaraan operasional',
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
                          onChanged: (v) =>
                              setState(() => _selectedVehicleTypeId = v),
                        ),
                        const Text(
                          'Kategori Trip (Pilih 1–2)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _categories.map((cat) {
                            final id = cat['id'].toString();
                            final selected = _selectedCategoryIds.contains(id);
                            return FilterChip(
                              label: Text(
                                cat['name']?.toString() ?? '-',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      selected ? Colors.white : Colors.black87,
                                ),
                              ),
                              selected: selected,
                              selectedColor: primaryColor,
                              checkmarkColor: Colors.white,
                              onSelected: (_) => _toggleCategory(id),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _priceCtrl,
                                label: 'Harga / Orang (Rp)',
                                hint: '450000',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final numVal = double.tryParse(v ?? '');
                                  if (numVal == null || numVal < 1) {
                                    return 'Harga tidak valid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _capacityCtrl,
                                label: 'Kuota Peserta',
                                hint: '15',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final intVal = int.tryParse(v ?? '');
                                  if (intVal == null || intVal < 1) {
                                    return 'Kuota tidak valid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        _buildTextField(
                          controller: _descriptionCtrl,
                          label: 'Deskripsi & Itinerary Singkat (Opsional)',
                          hint: 'Jelaskan rute dan pengalaman perjalanan...',
                          maxLines: 3,
                          isRequired: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Jadwal Perjalanan & Pendaftaran
                    _buildSection(
                      title: '2. Jadwal Perjalanan & Pendaftaran',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTile(
                                label: 'Tgl Berangkat',
                                value: _departureDate != null
                                    ? _formatDate(_departureDate!)
                                    : null,
                                onTap: () => _pickDate(
                                  initial: _departureDate,
                                  onPicked: (d) => _departureDate = d,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateTile(
                                label: 'Tgl Pulang',
                                value: _returnDate != null
                                    ? _formatDate(_returnDate!)
                                    : null,
                                onTap: () => _pickDate(
                                  initial: _returnDate ?? _departureDate,
                                  onPicked: (d) => _returnDate = d,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildDateTile(
                          label: 'Jam Keberangkatan (Opsional)',
                          value: _departureTime != null
                              ? _formatTime(_departureTime!)
                              : null,
                          icon: Icons.access_time,
                          onTap: () => _pickTime(
                            initial: _departureTime,
                            onPicked: (t) => _departureTime = t,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTile(
                                label: 'Buka Pendaftaran',
                                value: _regOpenDate != null
                                    ? _formatDate(_regOpenDate!)
                                    : null,
                                onTap: () => _pickDate(
                                  initial: _regOpenDate,
                                  onPicked: (d) => _regOpenDate = d,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateTile(
                                label: 'Tutup Pendaftaran',
                                value: _regCloseDate != null
                                    ? _formatDate(_regCloseDate!)
                                    : null,
                                onTap: () => _pickDate(
                                  initial: _regCloseDate ?? _regOpenDate,
                                  onPicked: (d) => _regCloseDate = d,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3. Penginapan (Opsional)
                    _buildSection(
                      title: '3. Informasi Penginapan (Opsional)',
                      children: [
                        _buildTextField(
                          controller: _accommodationNameCtrl,
                          label: 'Nama Penginapan / Homestay',
                          hint: 'Contoh: Homestay Cemoro Lawang',
                          isRequired: false,
                        ),
                        _buildTextField(
                          controller: _accommodationDetailCtrl,
                          label: 'Rincian Penginapan',
                          hint: 'Contoh: 1 kamar isi 2 orang, air hangat tersedia',
                          maxLines: 2,
                          isRequired: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 4. Titik Jemput & Turun
                    _buildSection(
                      title: '4. Titik Jemput & Turun (Maks 10)',
                      children: [
                        ..._pickupPoints.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          return _buildPickupCard(idx, item);
                        }),
                        if (_pickupPoints.length < 10)
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _pickupPoints.add(
                                  _PickupPointFormItem(type: 'PICKUP'),
                                );
                              });
                            },
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: const Text('Tambah Titik Jemput / Turun'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 5. Benefit Trip
                    _buildSection(
                      title: '5. Fasilitas & Benefit (Opsional)',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _benefitInputCtrl,
                                onSubmitted: (_) => _addBenefit(),
                                decoration: InputDecoration(
                                  hintText: 'Contoh: Tiket masuk TNBTS',
                                  hintStyle: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF9FAFB),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _addBenefit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Tambah',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        if (_benefits.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _benefits.asMap().entries.map((entry) {
                              return Chip(
                                label: Text(
                                  entry.value,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onDeleted: () {
                                  setState(() => _benefits.removeAt(entry.key));
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 6. Foto Trip (Galeri, Rundown, Kendaraan, Penginapan)
                    _buildSection(
                      title: '6. Dokumen & Foto Trip',
                      children: [
                        if (_existingImages.isNotEmpty) ...[
                          const Text(
                            'Foto Tersimpan Sebelumnya:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ..._existingImages.map((img) {
                            final type =
                                img['imageType'] ?? img['type'] ?? 'FOTO';
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.check_circle,
                                  color: Colors.green, size: 18),
                              title: Text(
                                '[$type] ${img['id'].toString().substring(0, 8)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 18),
                                onPressed: () => _deleteExistingImage(img),
                              ),
                            );
                          }),
                          const Divider(height: 20),
                        ],

                        // Foto Galeri (Wajib untuk terbit)
                        _buildPhotoPickerBlock(
                          label: 'Foto Galeri / Sampul Destinasi (Wajib Terbit, Maks 10)',
                          buttonText: 'Pilih Foto Galeri',
                          icon: Icons.photo_library_outlined,
                          files: _galleryPhotos,
                          onPick: () => _pickFiles(_galleryPhotos, 10),
                        ),
                        const SizedBox(height: 14),

                        // Foto Rundown (Wajib untuk terbit)
                        _buildPhotoPickerBlock(
                          label: 'Foto Rundown / Jadwal Perjalanan (Wajib Terbit, Maks 3)',
                          buttonText: 'Pilih Foto Rundown',
                          icon: Icons.event_note_outlined,
                          files: _rundownPhotos,
                          onPick: () => _pickFiles(_rundownPhotos, 3),
                        ),
                        const SizedBox(height: 14),

                        // Foto Kendaraan (Opsional)
                        _buildPhotoPickerBlock(
                          label: 'Foto Kendaraan (Opsional, Maks 5)',
                          buttonText: 'Pilih Foto Kendaraan',
                          icon: Icons.directions_bus_outlined,
                          files: _vehiclePhotos,
                          onPick: () => _pickFiles(_vehiclePhotos, 5),
                        ),
                        const SizedBox(height: 14),

                        // Foto Penginapan (Opsional)
                        _buildPhotoPickerBlock(
                          label: 'Foto Penginapan (Opsional, Maks 5)',
                          buttonText: 'Pilih Foto Penginapan',
                          icon: Icons.hotel_outlined,
                          files: _accommodationPhotos,
                          onPick: () => _pickFiles(_accommodationPhotos, 5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Tombol Simpan Draft & Terbitkan
                    if (_currentStatus == 'DRAFT')
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed:
                                  _isSubmitting ? null : () => _submit('DRAFT'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                side: BorderSide(color: primaryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _isEditMode ? 'Simpan Draft' : 'Simpan Draft',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () => _submit('PUBLISHED'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                backgroundColor: primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'Terbitkan Trip',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit(_currentStatus),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Simpan Perubahan Trip',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoPickerBlock({
    required String label,
    required String buttonText,
    required IconData icon,
    required List<PlatformFile> files,
    required VoidCallback onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: Icon(icon, size: 18),
          label: Text(
            files.isEmpty
                ? buttonText
                : '${files.length} file baru dipilih (Tambah)',
          ),
        ),
        if (files.isNotEmpty) ...[
          const SizedBox(height: 4),
          ...files.asMap().entries.map((entry) {
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined, size: 18),
              title: Text(
                entry.value.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close, size: 18, color: Colors.red),
                onPressed: () {
                  setState(() => files.removeAt(entry.key));
                },
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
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
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            validator: validator ??
                (val) {
                  if (isRequired && (val == null || val.trim().isEmpty)) {
                    return '$label wajib diisi';
                  }
                  return null;
                },
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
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

  Widget _buildDropdown({
    required String label,
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue =
        items.any((item) => item.value == value) ? value : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: safeValue,
            isExpanded: true,
            hint: Text(
              hint,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            items: items,
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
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

  Widget _buildDateTile({
    required String label,
    required String? value,
    required VoidCallback onTap,
    IconData icon = Icons.calendar_today_outlined,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value ?? 'Pilih',
                    style: TextStyle(
                      fontSize: 12,
                      color: value != null ? Colors.black87 : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPickupCard(int index, _PickupPointFormItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DropdownButton<String>(
                value: item.type,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'PICKUP', child: Text('PICKUP (Jemput)')),
                  DropdownMenuItem(value: 'DROPOFF', child: Text('DROPOFF (Turun)')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => item.type = v);
                },
              ),
              const Spacer(),
              if (_pickupPoints.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () {
                    setState(() {
                      item.dispose();
                      _pickupPoints.removeAt(index);
                    });
                  },
                ),
            ],
          ),
          TextField(
            controller: item.nameCtrl,
            decoration: const InputDecoration(
              hintText: 'Nama Lokasi (Contoh: Stasiun Tegal)',
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: item.addressCtrl,
            decoration: const InputDecoration(
              hintText: 'Alamat Lengkap (Opsional)',
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: item.mapUrlCtrl,
                  decoration: const InputDecoration(
                    hintText: 'URL Google Maps https://... (Opsional)',
                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _pickTime(
                  initial: item.pickupTime,
                  onPicked: (t) => item.pickupTime = t,
                ),
                icon: const Icon(Icons.access_time, size: 15),
                label: Text(
                  item.pickupTime != null ? _formatTime(item.pickupTime!) : 'Jam',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickupPointFormItem {
  final String? id;
  String type;
  final nameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final mapUrlCtrl = TextEditingController();
  TimeOfDay? pickupTime;

  _PickupPointFormItem({this.id, required this.type});

  JsonMap toJson(String Function(TimeOfDay) formatTime) {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'type': type,
      'name': nameCtrl.text.trim(),
      if (addressCtrl.text.trim().isNotEmpty)
        'address': addressCtrl.text.trim(),
      if (mapUrlCtrl.text.trim().isNotEmpty) 'mapUrl': mapUrlCtrl.text.trim(),
      if (pickupTime != null) 'pickupTime': formatTime(pickupTime!),
    };
  }

  void dispose() {
    nameCtrl.dispose();
    addressCtrl.dispose();
    mapUrlCtrl.dispose();
  }
}