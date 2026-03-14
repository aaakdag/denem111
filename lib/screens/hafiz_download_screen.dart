import 'package:flutter/material.dart';
import '../services/download_service.dart';

class HafizDownloadScreen extends StatefulWidget {
  const HafizDownloadScreen({super.key});
  @override
  State<HafizDownloadScreen> createState() => _HafizDownloadScreenState();
}

class _HafizDownloadScreenState extends State<HafizDownloadScreen> {
  final _ds = DownloadService();

  static const _hafizlar = [
    {'id': 'ar.alafasy', 'isim': 'Mishary Rashid Alafasy', 'ulke': 'Kuveyt'},
    {'id': 'ar.abdulbasitmurattal', 'isim': 'Abdulbasit (Murattel)', 'ulke': 'Misir'},
    {'id': 'ar.hudhaify', 'isim': 'Ali el-Hudayfi', 'ulke': 'Suudi Arabistan'},
    {'id': 'ar.minshawi', 'isim': 'Muhammed el-Minsawi', 'ulke': 'Misir'},
    {'id': 'ar.mahermuaiqly', 'isim': 'Mahir el-Muaykili', 'ulke': 'Suudi Arabistan'},
    {'id': 'ar.muhammadayyoub', 'isim': 'Muhammed Eyyub', 'ulke': 'Suudi Arabistan'},
  ];

  final Map<String, double> _progress = {};
  final Map<String, bool> _downloaded = {};

  @override
  void initState() {
    super.initState();
    _checkDownloads();
  }

  Future<void> _checkDownloads() async {
    for (final h in _hafizlar) {
      final isDownloaded = await _ds.isHafizDownloaded(h['id']!);
      if (mounted) {
        setState(() => _downloaded[h['id']!] = isDownloaded);
      }
    }
  }

  void _download(Map<String, String> hafiz) {
    setState(() => _progress[hafiz['id']!] = 0.0);
    _ds.downloadHafiz(
      hafiz['id']!,
      (progress, current, total) {
        if (mounted) setState(() => _progress[hafiz['id']!] = progress);
      },
      onComplete: () {
        if (mounted) {
          setState(() {
            _progress.remove(hafiz['id']!);
            _downloaded[hafiz['id']!] = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${hafiz['isim']} indirildi!'),
              backgroundColor: const Color(0xFF1a5c38),
            ),
          );
        }
      },
      onError: (e) {
        if (mounted) setState(() => _progress.remove(hafiz['id']!));
      },
    );
  }

  Future<void> _delete(Map<String, String> hafiz) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${hafiz['isim']} silinsin mi?'),
        content: const Text('Indirilen tum sureler silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Iptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _ds.deleteHafiz(hafiz['id']!);
      if (mounted) setState(() => _downloaded[hafiz['id']!] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hafiz Indir / Yonet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: const Color(0xFF1a5c38).withOpacity(0.1),
            child: const Text(
              'Her hafiz yaklasik 900MB yer kaplar. Indirmeden once yeterli depolama alani oldugundan emin olun.',
              style: TextStyle(fontSize: 12, color: Color(0xFF1a5c38)),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _hafizlar.length,
              itemBuilder: (ctx, i) {
                final h = Map<String, String>.from(_hafizlar[i]);
                final isDownloaded = _downloaded[h['id']] ?? false;
                final isDownloading = _progress.containsKey(h['id']);
                final progress = _progress[h['id']] ?? 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5EC),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                '🎙️',
                                style: TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  h['isim']!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  h['ulke']!,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isDownloaded)
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5EC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Indirildi',
                                    style: TextStyle(
                                      color: Color(0xFF1a5c38),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () => _delete(h),
                                ),
                              ],
                            )
                          else if (!isDownloading)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1a5c38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () => _download(h),
                              child: const Text(
                                'Indir',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      if (isDownloading) ...[
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFF1a5c38),
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(progress * 114).toInt()}/114 sure indiriliyor...',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
