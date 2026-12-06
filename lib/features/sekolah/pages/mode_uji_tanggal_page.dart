import 'package:material_ui/material_ui.dart';
import 'package:schoolcare/core/theme/app_colors.dart';
import 'package:schoolcare/core/utils/fmt.dart';
import 'package:schoolcare/shared/data/tanggal_repository.dart';

/// Pihak Sekolah memilih "tanggal uji" supaya absensi bisa dicoba di luar hari sekolah.
/// Selama aktif, server dan aplikasi guru menganggap tanggal itu sebagai hari ini.
class ModeUjiTanggalPage extends StatefulWidget {
  const ModeUjiTanggalPage({super.key});

  @override
  State<ModeUjiTanggalPage> createState() => _ModeUjiTanggalPageState();
}

class _ModeUjiTanggalPageState extends State<ModeUjiTanggalPage> {
  final _repo = TanggalRepository();
  DateTime? _uji;
  DateTime? _hariIni;
  bool _memuat = true;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final uji = await _repo.tanggalUji();
    final hariIni = await _repo.hariIni();
    if (mounted) {
      setState(() {
        _uji = uji;
        _hariIni = hariIni;
        _memuat = false;
      });
    }
  }

  Future<void> _simpan(DateTime? tanggal) async {
    setState(() => _menyimpan = true);
    try {
      await _repo.setTanggalUji(tanggal);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tanggal == null
              ? 'Mode uji dimatikan. Aplikasi kembali memakai tanggal sebenarnya.'
              : 'Mode uji aktif: hari ini dianggap ${Fmt.hari(tanggal)}.'),
        ),
      );
      await _muat();
    } catch (e) {
      debugPrint('ModeUjiTanggalPage: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan. Pastikan migration mode_uji_tanggal sudah dijalankan.')),
        );
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _pilih() async {
    final n = DateTime.now();
    final awal = _uji ?? _hariSekolahBerikutnya(n);
    final t = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(n.year - 1),
      lastDate: DateTime(n.year + 1, 12, 31),
      helpText: 'Pilih tanggal uji',
      // Hari Minggu tidak punya jadwal, jadi tidak bisa dipilih.
      selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
    );
    if (t != null) await _simpan(t);
  }

  static DateTime _hariSekolahBerikutnya(DateTime n) {
    var d = DateTime(n.year, n.month, n.day);
    while (d.weekday == DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final aktif = _uji != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Mode Uji Tanggal')),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(aktif ? Icons.science : Icons.event_available,
                        color: aktif ? AppColors.orange : AppColors.pink),
                    title: Text(aktif ? 'Mode uji AKTIF' : 'Mode uji mati'),
                    subtitle: Text(
                      'Hari ini menurut aplikasi: ${_hariIni == null ? '-' : Fmt.hari(_hariIni!)}',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pakai untuk mencoba absensi guru dan absensi siswa per jam di luar hari sekolah '
                  '(mis. hari Minggu). Selama aktif, semua akun menganggap tanggal uji sebagai hari ini, '
                  'dan absensi yang dibuat tersimpan dengan tanggal tersebut.\n\n'
                  'Matikan lagi setelah selesai menguji.',
                  style: TextStyle(fontSize: 13, color: AppColors.white),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _menyimpan ? null : _pilih,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(aktif ? 'Ganti Tanggal Uji' : 'Pilih Tanggal Uji'),
                ),
                if (aktif) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _menyimpan ? null : () => _simpan(null),
                    icon: const Icon(Icons.power_settings_new),
                    label: const Text('Matikan Mode Uji'),
                  ),
                ],
              ],
            ),
    );
  }
}
