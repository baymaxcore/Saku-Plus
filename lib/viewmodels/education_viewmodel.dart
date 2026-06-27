import 'package:flutter/material.dart';

class EducationArticle {
  final String id;
  final String category;
  final String title;
  final String summary;
  final Color tagColor;
  final IconData icon;
  final String content;

  EducationArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.tagColor,
    required this.icon,
    required this.content,
  });
}

class EducationViewModel extends ChangeNotifier {
  final List<EducationArticle> articles = [
    EducationArticle(
      id: 'budgeting',
      category: 'Budgeting',
      title: 'Metode Budgeting 50/30/20',
      summary: 'Rencanakan penggunaan uang dengan 50% kebutuhan, 30% keinginan, 20% tabungan.',
      tagColor: const Color(0xFF4CAF50),
      icon: Icons.pie_chart,
      content: 'Pelajari cara membagi pendapatan menjadi: \n\n- 50% Kebutuhan: bayar kost, makan, transportasi.\n- 30% Keinginan: hiburan, nongkrong, belanja.\n- 20% Tabungan: dana darurat, investasi, pendidikan.\n\nGunakan Saku+ untuk memantau setiap kategori agar anggaran kampus tetap aman.',
    ),
    EducationArticle(
      id: 'investasi',
      category: 'Investasi',
      title: 'Dasar-dasar Investasi untuk Pemula',
      summary: 'Pahami instrumen investasi sederhana untuk mulai menumbuhkan uangmu.',
      tagColor: const Color(0xFF2196F3),
      icon: Icons.trending_up,
      content: 'Mulai dari: \n\n- Menabung dulu untuk dana darurat.\n- Pilih instrumen rendah risiko seperti reksa dana pasar uang.\n- Pelajari biaya dan jangka waktu investasi.\n- Diversifikasi agar modal lebih aman.',
    ),
    EducationArticle(
      id: 'peringatan',
      category: 'Peringatan',
      title: 'Bahaya Pinjaman Online (Pinjol)',
      summary: 'Kenali risiko utang cepat agar keuanganmu tidak terjebak bunga tinggi.',
      tagColor: const Color(0xFFFF5252),
      icon: Icons.warning,
      content: 'Hati-hati dengan pinjaman online: \n\n- Bunga tinggi dan denda berlipat.\n- Syarat data pribadi yang sensitif.\n- Hindari jika belum punya rencana angsuran.\n- Lebih baik pakai dana darurat atau pinjaman keluarga bila perlu.',
    ),
    EducationArticle(
      id: 'tabungan',
      category: 'Tabungan',
      title: 'Cara Membuat Dana Darurat',
      summary: 'Buat target tabungan agar biaya mendadak seperti sakit atau perbaikan bisa ditanggung.',
      tagColor: const Color(0xFF9C27B0),
      icon: Icons.savings,
      content: 'Langkah membuat dana darurat: \n\n- Tentukan target 3-6 bulan pengeluaran rutin.\n- Sisihkan sebagian pemasukan setiap bulan.\n- Simpan di rekening terpisah.\n- Jangan gunakan kecuali benar-benar darurat.',
    ),
  ];
}
