import 'package:flutter/material.dart';
import 'services/api_service_siswa.dart';
import 'services/sesi_siswa.dart';

const List<String> _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _inisialDari(String nama) {
  final bersih = nama.trim();
  if (bersih.isEmpty) return 'S';
  final bagian = bersih.split(RegExp(r'\s+'));
  if (bagian.length == 1) return bagian.first[0].toUpperCase();
  return (bagian[0][0] + bagian[1][0]).toUpperCase();
}

String _formatTanggal(DateTime dt) {
  return '${dt.day} ${_namaBulan[dt.month - 1]} ${dt.year}';
}

String _formatTanggalDb(String? value) {
  final t = DateTime.tryParse((value ?? '').trim());
  if (t == null) return '-';
  return _formatTanggal(t);
}

String _formatWaktu(DateTime dt) {
  final jam = dt.hour.toString().padLeft(2, '0');
  final menit = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${_namaBulan[dt.month - 1]} ${dt.year} • $jam.$menit';
}

class EditProfilSiswa extends StatefulWidget {
  const EditProfilSiswa({super.key});

  @override
  State<EditProfilSiswa> createState() => _EditProfilSiswaState();
}

class _EditProfilSiswaState extends State<EditProfilSiswa> {
  late TextEditingController _namaController;
  late TextEditingController _emailController;
  late TextEditingController _teleponController;
  late TextEditingController _alamatController;

  DateTime? _tanggalLahir;
  String? _jenisKelamin;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: SesiSiswa.nama ?? '');
    _emailController = TextEditingController(text: SesiSiswa.email ?? '');
    _teleponController = TextEditingController(text: SesiSiswa.noTelp ?? '');
    _alamatController = TextEditingController(text: SesiSiswa.alamat ?? '');
    _tanggalLahir = DateTime.tryParse((SesiSiswa.tanggalLahir ?? '').trim());
    final jk = (SesiSiswa.jenisKelamin ?? '').trim();
    _jenisKelamin = jk.isEmpty ? null : jk;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  String _tanggalDb(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pilihTanggalLahir() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir ?? DateTime(2009, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2660F6),
              onPrimary: Colors.white,
              onSurface: Color(0xFF20243C),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _tanggalLahir = picked);
    }
  }

  void _pilihJenisKelamin() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        Widget pilihan(String nilai) {
          final aktif = _jenisKelamin == nilai;
          return ListTile(
            title: Text(nilai,
                style: const TextStyle(
                    fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700)),
            trailing: aktif
                ? const Icon(Icons.check, color: Color(0xFF2660F6))
                : null,
            onTap: () {
              setState(() => _jenisKelamin = nilai);
              Navigator.pop(sheetContext);
            },
          );
        }

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Jenis Kelamin',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Nunito Sans',
                  color: Color(0xFF20243C),
                ),
              ),
              const SizedBox(height: 16),
              pilihan('Perempuan'),
              pilihan('Laki-laki'),
            ],
          ),
        );
      },
    );
  }

  Future<void> _simpanProfil() async {
    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    void gagal(String pesan) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesan), backgroundColor: Colors.red),
      );
    }

    if (nama.isEmpty) {
      gagal('Nama lengkap tidak boleh kosong.');
      return;
    }
    if (email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      gagal('Format email siswa tidak valid.');
      return;
    }
    final idSiswa = SesiSiswa.idSiswa;
    if (idSiswa == null) {
      gagal('Sesi siswa tidak ditemukan. Silakan login ulang.');
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final tersimpan = await ApiServiceSiswa.updateSiswa(
        idSiswa: idSiswa,
        nama: nama,
        email: email,
        noTelp: _teleponController.text,
        tanggalLahir: _tanggalDb(_tanggalLahir),
        jenisKelamin: _jenisKelamin,
        alamat: _alamatController.text,
      );
      SesiSiswa.perbaruiProfil(
        nama: '${tersimpan?['nama'] ?? nama}',
        email: tersimpan?['email']?.toString(),
        noTelp: tersimpan?['no_telp']?.toString(),
        tanggalLahir: tersimpan?['tanggal_lahir']?.toString(),
        jenisKelamin: tersimpan?['jenis_kelamin']?.toString(),
        alamat: tersimpan?['alamat']?.toString(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      gagal('Gagal menyimpan profil: $e');
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nis = SesiSiswa.nis ?? '-';
    final kelas = SesiSiswa.kelas ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(Icons.arrow_back_rounded,
                          color: Color(0xFF20243C), size: 22),
                    ),
                  ),
                  const Text(
                    'Edit profil',
                    style: TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 20,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const ShapeDecoration(
                        color: Color(0xFFBEEEDB),
                        shape: OvalBorder(),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _inisialDari(_namaController.text),
                        style: const TextStyle(
                          color: Color(0xFF247C60),
                          fontSize: 28,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Ubah foto profil belum tersedia. Hubungi admin sekolah.'),
                            backgroundColor: Color(0xFF2660F6),
                          ),
                        );
                      },
                      child: const Text(
                        'Ubah foto profil',
                        style: TextStyle(
                          color: Color(0xFF2660F6),
                          fontSize: 13,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Text(
                      'JPG atau PNG • Maksimal 2 MB',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 10.5,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Data pribadi',
                style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 16,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              _buildInputField(
                label: 'Nama lengkap',
                controller: _namaController,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              _buildInputField(
                label: 'Email siswa',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                suffixIcon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                label: 'Nomor telepon',
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                suffixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildClickableBox(
                      label: 'Tanggal lahir',
                      value: _tanggalLahir == null
                          ? 'Pilih tanggal'
                          : _formatTanggal(_tanggalLahir!),
                      icon: Icons.calendar_today_outlined,
                      onTap: _pilihTanggalLahir,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildClickableBox(
                      label: 'Jenis kelamin',
                      value: _jenisKelamin ?? 'Pilih',
                      icon: Icons.arrow_drop_down_rounded,
                      onTap: _pilihJenisKelamin,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInputField(
                label: 'Alamat',
                controller: _alamatController,
                maxLines: 2,
              ),
              const SizedBox(height: 22),
              const Text(
                'Data sekolah',
                style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 16,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Column(
                  children: [
                    _InfoItemRow(label: 'NIS', val: nis),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _InfoItemRow(label: 'Kelas', val: kelas),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    const _InfoItemRow(label: 'Sekolah', val: 'SMA DIRGANTARA'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: Color(0xFFC98A12), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Data sekolah dikelola admin',
                            style: TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 12.5,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Hubungi admin jika NIS atau kelasmu perlu diperbaiki.',
                            style: TextStyle(
                              color: Color(0xFF777D90),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _menyimpan ? null : _simpanProfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2660F6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _menyimpan
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Simpan perubahan',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w800),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.check_rounded, size: 18),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? suffixIcon,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF20243C),
            fontSize: 12.5,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE7E9EF)),
          ),
          padding: EdgeInsets.only(
              left: 16, right: suffixIcon != null ? 14 : 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  maxLines: maxLines,
                  onChanged: onChanged,
                  style: const TextStyle(
                    color: Color(0xFF20243C),
                    fontSize: 14,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (suffixIcon != null)
                Icon(suffixIcon, color: const Color(0xFF777D90), size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClickableBox({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF20243C),
            fontSize: 12.5,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE7E9EF)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 13,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(icon, color: const Color(0xFF777D90), size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoItemRow extends StatelessWidget {
  final String label;
  final String val;
  const _InfoItemRow({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF20243C),
                fontSize: 12,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilSiswaScreen extends StatefulWidget {
  const ProfilSiswaScreen({
    super.key,
    this.baruDiperbarui = false,
    this.diperbaruiPada,
  });

  final bool baruDiperbarui;
  final DateTime? diperbaruiPada;

  @override
  State<ProfilSiswaScreen> createState() => _ProfilSiswaScreenState();
}

class _ProfilSiswaScreenState extends State<ProfilSiswaScreen> {
  late bool _baruDiperbarui;
  late DateTime _diperbaruiPada;

  @override
  void initState() {
    super.initState();
    _baruDiperbarui = widget.baruDiperbarui;
    _diperbaruiPada = widget.diperbaruiPada ?? DateTime.now();
  }

  Future<void> _editProfil() async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const EditProfilSiswa()),
    );
    if (berubah == true && mounted) {
      setState(() {
        _baruDiperbarui = true;
        _diperbaruiPada = DateTime.now();
      });
    }
  }

  Widget _barisInfo(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF777D90),
                fontSize: 12,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF20243C),
                fontSize: 12,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = SesiSiswa.nama ?? 'Siswa';
    final kelas = SesiSiswa.kelas ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(Icons.arrow_back_rounded,
                          color: Color(0xFF20243C), size: 22),
                    ),
                  ),
                  const Text(
                    'Profil siswa',
                    style: TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 20,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_baruDiperbarui) ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F6EE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFC9EBD9)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: Color(0xFF1E9E6A), size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profil berhasil diperbarui',
                              style: TextStyle(
                                color: Color(0xFF1E7A55),
                                fontSize: 13,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Informasi terbaru sudah tersimpan',
                              style: TextStyle(
                                color: Color(0xFF4B8F73),
                                fontSize: 11,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const ShapeDecoration(
                        color: Color(0xFFBEEEDB),
                        shape: OvalBorder(),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _inisialDari(nama),
                        style: const TextStyle(
                          color: Color(0xFF247C60),
                          fontSize: 28,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 24,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7F3E4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Siswa aktif • $kelas',
                        style: const TextStyle(
                          color: Color(0xFF247C60),
                          fontSize: 11.5,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'SMA DIRGANTARA',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 10.5,
                        letterSpacing: 1,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi pribadi',
                      style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 15,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _barisInfo('NIS', SesiSiswa.nis ?? '-'),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _barisInfo('Tanggal lahir', _formatTanggalDb(SesiSiswa.tanggalLahir)),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _barisInfo('Jenis kelamin', SesiSiswa.jenisKelamin ?? '-'),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _barisInfo('Telepon', SesiSiswa.noTelp ?? '-'),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _barisInfo('Email siswa', SesiSiswa.email ?? '-'),
                    const Divider(color: Color(0xFFF1F3F7), height: 1),
                    _barisInfo('Alamat', SesiSiswa.alamat ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _editProfil,
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: ShapeDecoration(
                    color: const Color(0xFFE9F0FE),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Edit profil',
                        style: TextStyle(
                          color: Color(0xFF2660F6),
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.edit_outlined,
                          color: Color(0xFF2660F6), size: 17),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Terakhir diperbarui ${_formatWaktu(_diperbaruiPada)}',
                  style: const TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 10.5,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
