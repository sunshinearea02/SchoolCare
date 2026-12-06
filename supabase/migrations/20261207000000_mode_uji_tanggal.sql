-- =====================================================================
-- SchoolCare · Mode Uji Tanggal
--
-- Untuk menguji absensi di luar hari sekolah (mis. hari Minggu), Pihak Sekolah
-- bisa memilih "tanggal uji" dari aplikasi (menu Mode Uji Tanggal).
-- Selama aktif, fungsi tanggal_hari_ini() memakai tanggal itu, sehingga
-- semua aturan "hanya hari ini" (RLS, default kolom tanggal, validasi hari
-- jadwal) ikut tanggal uji. Kosongkan lagi setelah selesai menguji.
--
-- Hanya akun manajemen yang boleh mengubahnya; guru tetap tidak bisa
-- memilih tanggal sendiri.
--
-- Jalankan sekali di SQL Editor Supabase.
-- =====================================================================

create table public.pengaturan_aplikasi (
  kunci text not null,
  nilai text,
  diubah_oleh uuid default auth.uid(),
  updated_at timestamp with time zone default now() not null,
  constraint pengaturan_aplikasi_pkey primary key (kunci),
  constraint pengaturan_aplikasi_diubah_oleh_fkey foreign key (diubah_oleh) references public.profiles(id) on delete set null,
  -- tanggal_uji harus berupa tanggal yyyy-mm-dd atau kosong
  constraint pengaturan_tanggal_uji_check check (kunci <> 'tanggal_uji' or nilai is null or nilai ~ '^\d{4}-\d{2}-\d{2}$')
);

create trigger trg_pengaturan_aplikasi_updated_at before update on public.pengaturan_aplikasi
  for each row execute function set_updated_at();

alter table public.pengaturan_aplikasi enable row level security;

-- Semua pengguna aktif boleh membaca (aplikasi menampilkan tanda "Mode uji").
create policy pengaturan_select on public.pengaturan_aplikasi as permissive for select to authenticated
  using (is_pengguna_aktif());

create policy pengaturan_kelola on public.pengaturan_aplikasi as permissive for all to authenticated
  using (is_manajemen())
  with check (is_manajemen());

-- "Hari ini" menurut server (WIB), atau tanggal uji bila diaktifkan.
-- security definer: dipakai di dalam RLS, jadi harus bisa membaca pengaturan_aplikasi.
create or replace function public.tanggal_hari_ini()
 returns date
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select coalesce(
    (select nilai::date from public.pengaturan_aplikasi
      where kunci = 'tanggal_uji' and nilai is not null),
    (now() at time zone 'Asia/Jakarta')::date)
$function$;
