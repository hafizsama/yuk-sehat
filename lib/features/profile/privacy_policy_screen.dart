import 'package:material_ui/material_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebijakan privasi'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 32 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24473E),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: Colors.white,
                              size: 40,
                            ),
                            SizedBox(height: 18),
                            Text(
                              'Kebijakan Privasi Yuk Sehat',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Terakhir diperbarui: 30 Desember 2026',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Yuk Sehat merupakan aplikasi pencatatan dan '
                        'pemantauan kesehatan pribadi yang dirancang '
                        'untuk membantu pengguna dewasa mengelola '
                        'informasi kesehatan dan kebiasaan sehari-hari.\n\n'
                        'Kami menghargai privasi pengguna dan berkomitmen '
                        'untuk menjaga kerahasiaan informasi pribadi '
                        'yang digunakan dalam aplikasi.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.7,
                        ),
                      ),

                      const _PolicySection(
                        title: '1. Jenis Data',
                        content:
                            'Data yang dapat dimasukkan oleh pengguna meliputi:\n\n'
                            '• Informasi profil pribadi.\n'
                            '• Berat badan, tinggi badan, tekanan darah, '
                            'denyut jantung, dan suhu tubuh.\n'
                            '• Catatan konsumsi air, tidur, dan aktivitas fisik.\n'
                            '• Jadwal dan pengingat obat.\n'
                            '• Catatan suasana hati dan gejala kesehatan.\n'
                            '• Target harian dan preferensi aplikasi.',
                      ),

                      const _PolicySection(
                        title: '2. Penyimpanan Data',
                        content:
                            'Informasi kesehatan dan profil disimpan secara '
                            'lokal pada perangkat menggunakan database SQLite. '
                            'Preferensi aplikasi disimpan melalui penyimpanan '
                            'pengaturan lokal.\n\n'
                            'Yuk Sehat tidak memerlukan akun online dan '
                            'tidak menggunakan server pengembang untuk '
                            'menyimpan catatan kesehatan pengguna.',
                      ),

                      const _PolicySection(
                        title: '3. Penggunaan Data',
                        content:
                            'Data digunakan untuk:\n\n'
                            '• Menampilkan riwayat kesehatan.\n'
                            '• Menyajikan statistik dan ringkasan perkembangan.\n'
                            '• Mengelola target kesehatan pribadi.\n'
                            '• Menjalankan pengingat obat.\n'
                            '• Menghasilkan laporan kesehatan dalam format PDF.\n\n'
                            'Aplikasi tidak menggunakan data kesehatan '
                            'untuk periklanan atau penjualan data.',
                      ),

                      const _PolicySection(
                        title: '4. Berbagi Data',
                        content:
                            'Yuk Sehat tidak secara otomatis mengirimkan '
                            'catatan kesehatan kepada pengembang '
                            'atau pihak ketiga.\n\n'
                            'Pengguna dapat memilih untuk mengekspor, '
                            'mencetak, atau membagikan laporan kesehatan '
                            'dalam format PDF. Pengguna bertanggung jawab '
                            'menentukan pihak penerima dokumen tersebut.',
                      ),

                      const _PolicySection(
                        title: '5. Izin Aplikasi',
                        content:
                            'Aplikasi menggunakan izin notifikasi, getaran, '
                            'dan penerimaan informasi saat perangkat selesai '
                            'dinyalakan ulang untuk mendukung fungsi '
                            'pengingat lokal.',
                      ),

                      const _PolicySection(
                        title: '6. Keamanan Data',
                        content:
                            'Yuk Sehat menggunakan penyimpanan lokal '
                            'aplikasi dan mekanisme perlindungan perangkat '
                            'Android. Pencadangan otomatis aplikasi '
                            'dikonfigurasi untuk dinonaktifkan guna '
                            'mengurangi risiko penyebaran informasi '
                            'kesehatan pribadi.\n\n'
                            'Pengguna disarankan menggunakan penguncian '
                            'layar perangkat dan menjaga keamanan laporan '
                            'PDF yang telah diekspor.',
                      ),

                      const _PolicySection(
                        title: '7. Penyimpanan dan Penghapusan Data',
                        content:
                            'Data disimpan pada perangkat selama pengguna '
                            'mempertahankannya.\n\n'
                            'Pengguna dapat menghapus profil dan catatan '
                            'kesehatan melalui menu Privasi dan Data '
                            'dalam aplikasi.\n\n'
                            'Dokumen PDF yang telah dibagikan atau disimpan '
                            'di luar aplikasi tidak ikut terhapus. Data lokal '
                            'juga mungkin tidak dapat dipulihkan secara '
                            'otomatis setelah penghapusan aplikasi atau '
                            'pergantian perangkat.',
                      ),

                      const _PolicySection(
                        title: '8. Privasi Anak',
                        content:
                            'Yuk Sehat ditujukan untuk pengguna berusia '
                            '18 tahun ke atas dan tidak dirancang khusus '
                            'untuk anak-anak.',
                      ),

                      const _PolicySection(
                        title: '9. Batasan Penggunaan',
                        content:
                            'Yuk Sehat bukan perangkat medis dan tidak '
                            'dimaksudkan untuk mendiagnosis, mengobati, '
                            'menyembuhkan, atau mencegah penyakit.\n\n'
                            'Informasi yang ditampilkan tidak menggantikan '
                            'konsultasi, pemeriksaan, maupun penanganan '
                            'oleh tenaga kesehatan profesional.',
                      ),

                      const _PolicySection(
                        title: '10. Perubahan Kebijakan',
                        content:
                            'Kebijakan privasi ini dapat diperbarui apabila '
                            'terdapat perubahan fitur atau pengelolaan '
                            'data pada aplikasi.',
                      ),

                      const _PolicySection(
                        title: '11. Kontak Pengembang',
                        content:
                            'Apabila terdapat pertanyaan mengenai kebijakan '
                            'privasi atau pengelolaan data pengguna, '
                            'silakan menghubungi pengelola aplikasi:\n\n'
                            'Nama aplikasi: Yuk Sehat\n'
                            'Email: nagiaoe2694@gmail.com',
                      ),

                      const _PolicySection(
                        title: 'Kebijakan Privasi Online',
                        content: 'https://sites.google.com/view/yuk-sehat-kebijakan-privasi',
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
        ],
      ),
    );
  }
}
