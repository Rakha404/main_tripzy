import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'services/bureau_service.dart';

class BureauApplyPage extends StatefulWidget {
  const BureauApplyPage({super.key});

  @override
  State<BureauApplyPage> createState() => _BureauApplyPageState();
}

class _BureauApplyPageState extends State<BureauApplyPage> {
  final Color primaryColor = const Color(0xFF00647B);
  final Color accentColor = const Color(0xFFFF6B00);
  final Color bgColor = const Color(0xFFF5F8FA);

  final _formKey = GlobalKey<FormState>();
  final _bureauService = BureauService();

  final _companyNameCtrl = TextEditingController();
  final _companyPhoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  PlatformFile? _nibFile;
  PlatformFile? _npwpFile;
  PlatformFile? _picKtpFile;
  PlatformFile? _siupFile;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _companyPhoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile(String type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    setState(() {
      switch (type) {
        case 'nib':
          _nibFile = result.files.first;
          break;
        case 'npwp':
          _npwpFile = result.files.first;
          break;
        case 'ktp':
          _picKtpFile = result.files.first;
          break;
        case 'siup':
          _siupFile = result.files.first;
          break;
      }
    });
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nibFile == null ||
        _npwpFile == null ||
        _picKtpFile == null ||
        _siupFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap unggah seluruh 4 dokumen legalitas wajib.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _bureauService.applyBureau(
        companyName: _companyNameCtrl.text.trim(),
        companyPhone: _companyPhoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        nibFile: _nibFile!,
        npwpFile: _npwpFile!,
        picKtpFile: _picKtpFile!,
        siupFile: _siupFile!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengajuan Mitra Biro berhasil dikirim! Menunggu verifikasi Admin.',
          ),
          backgroundColor: Colors.green,
        ),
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
          'Daftar Mitra Biro',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBanner(),
              const SizedBox(height: 16),

              _buildSectionCard(
                title: '1. Profil Usaha Biro',
                children: [
                  _buildInput(
                    _companyNameCtrl,
                    'Nama Biro / PT / CV',
                    'Contoh: PT Nusantara Jelajah Wisata',
                  ),
                  _buildInput(
                    _companyPhoneCtrl,
                    'Nomor WhatsApp / Telepon Biro',
                    '0812xxxxxxxx',
                    keyboardType: TextInputType.phone,
                  ),
                  _buildInput(_cityCtrl, 'Kota / Kabupaten', 'Contoh: Tegal'),
                  _buildInput(
                    _addressCtrl,
                    'Alamat Kantor Lengkap',
                    'Jl. Merdeka No. 10...',
                    maxLines: 2,
                  ),
                  _buildInput(
                    _descriptionCtrl,
                    'Deskripsi Singkat Biro (Opsional)',
                    'Ceritakan layanan open trip Anda',
                    maxLines: 3,
                    isRequired: false,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildSectionCard(
                title: '2. Unggah Berkas Legalitas (PDF/JPG/PNG, Maks 5MB)',
                children: [
                  _buildFilePickerTile(
                    'Dokumen NIB',
                    _nibFile,
                    () => _pickFile('nib'),
                  ),
                  const SizedBox(height: 10),
                  _buildFilePickerTile(
                    'Dokumen NPWP',
                    _npwpFile,
                    () => _pickFile('npwp'),
                  ),
                  const SizedBox(height: 10),
                  _buildFilePickerTile(
                    'KTP Penanggung Jawab',
                    _picKtpFile,
                    () => _pickFile('ktp'),
                  ),
                  const SizedBox(height: 10),
                  _buildFilePickerTile(
                    'Dokumen SIUP / Tanda Daftar Usaha',
                    _siupFile,
                    () => _pickFile('siup'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitApplication,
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
                          'Kirim Pengajuan Mitra Biro',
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

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF5FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: primaryColor),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Lengkapi profil usaha dan 4 berkas legalitas untuk mulai menerbitkan paket open trip di Tripzy.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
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

  Widget _buildInput(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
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
            validator: (val) {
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

  Widget _buildFilePickerTile(
    String label,
    PlatformFile? file,
    VoidCallback onTap,
  ) {
    final isSelected = file != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0FDF4) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.upload_file_outlined,
              color: isSelected ? Colors.green : primaryColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isSelected ? file.name : 'Ketuk untuk memilih file',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.green.shade800 : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              isSelected ? 'Ganti' : 'Pilih',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
