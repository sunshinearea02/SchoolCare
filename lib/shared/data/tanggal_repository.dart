import 'package:schoolcare/core/config/supabase_config.dart';
import 'package:schoolcare/core/utils/fmt.dart';

/// "Hari ini" menurut server (WIB), bukan jam HP.
///
/// Mengikuti Mode Uji Tanggal: kalau Pihak Sekolah memilih tanggal uji,
/// server dan aplikasi sama-sama menganggap tanggal itu sebagai hari ini,
/// sehingga absensi bisa diuji di luar hari sekolah (mis. hari Minggu).
class TanggalRepository {
  static const _kunci = 'tanggal_uji';

  /// Tanggal hari ini dari fungsi database tanggal_hari_ini().
  /// Kalau gagal (mis. tanpa koneksi), pakai tanggal HP.
  Future<DateTime> hariIni() async {
    try {
      final v = await supabase.rpc('tanggal_hari_ini');
      return DateTime.parse(v as String);
    } catch (_) {
      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day);
    }
  }

  /// Tanggal uji yang sedang aktif, atau null bila mode uji mati.
  Future<DateTime?> tanggalUji() async {
    try {
      final row = await supabase.from('pengaturan_aplikasi').select('nilai').eq('kunci', _kunci).maybeSingle();
      final nilai = row?['nilai'] as String?;
      return nilai == null ? null : DateTime.parse(nilai);
    } catch (_) {
      return null; // tabel belum dibuat → mode uji dianggap mati
    }
  }

  /// Hanya akun manajemen (dijaga RLS). [tanggal] null = matikan mode uji.
  Future<void> setTanggalUji(DateTime? tanggal) async {
    await supabase.from('pengaturan_aplikasi').upsert({
      'kunci': _kunci,
      'nilai': tanggal == null ? null : Fmt.db(tanggal),
    }, onConflict: 'kunci');
  }
}
