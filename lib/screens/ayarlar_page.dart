import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../data/quran_data.dart';
import 'hafiz_download_screen.dart';

class AyarlarPage extends StatelessWidget {
  const AyarlarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final karanlik = state.karanlikTema;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // GORUNUM
          _Baslik('Gorunum'),
          _KartItem(
            ikon: Icons.dark_mode,
            baslik: 'Karanlik Tema',
            alt: 'Goz yormayan koyu tema',
            trailing: Switch(
              value: karanlik,
              onChanged: (_) => state.temaDegistir(),
              activeColor: const Color(0xFF1a5c38),
            ),
          ),
          const SizedBox(height: 16),

          // DIL
          _Baslik('Dil / Language'),
          ...['tr', 'en', 'de', 'fr'].map((dil) {
            final isimler = {'tr': 'Turkce', 'en': 'English', 'de': 'Deutsch', 'fr': 'Francais'};
            final bayraklar = {'tr': '🇹🇷', 'en': '🇬🇧', 'de': '🇩🇪', 'fr': '🇫🇷'};
            return _KartItem(
              ikon: null,
              emoji: bayraklar[dil]!,
              baslik: isimler[dil]!,
              alt: dil == 'tr' ? 'Varsayilan' : '',
              trailing: Radio<String>(
                value: dil,
                groupValue: state.dil,
                onChanged: (v) => state.dilDegistir(v!),
                activeColor: const Color(0xFF1a5c38),
              ),
            );
          }),
          const SizedBox(height: 16),

          // HAFIZ
          _Baslik('Hafiz Secimi'),
          ...QuranData.hafizlar.map((h) => _KartItem(
            ikon: Icons.mic,
            baslik: h['isim']!,
            alt: h['ulke']!,
            trailing: Radio<String>(
              value: h['id']!,
              groupValue: state.seciliHafiz,
              onChanged: (v) => state.hafizDegistir(v!),
              activeColor: const Color(0xFF1a5c38),
            ),
          )),
          const SizedBox(height: 16),

          // KURAN OKUNUSU (Feature 2)
          _Baslik('Kuran Okunusu'),
          _KartItem(
            ikon: Icons.translate,
            baslik: 'Turkce Okunus',
            alt: 'Harf cevirisi Turkce harflerle',
            trailing: Radio<String>(
              value: 'turkce',
              groupValue: state.okunusTipi,
              onChanged: (v) => state.okunusTipiDegistir(v!),
              activeColor: const Color(0xFF1a5c38),
            ),
          ),
          _KartItem(
            ikon: Icons.language,
            baslik: 'Uluslararasi Transliterasyon',
            alt: 'Latin alfabesiyle uluslararasi okunus',
            trailing: Radio<String>(
              value: 'arapca',
              groupValue: state.okunusTipi,
              onChanged: (v) => state.okunusTipiDegistir(v!),
              activeColor: const Color(0xFF1a5c38),
            ),
          ),
          const SizedBox(height: 16),

          // OFFLINE ICERIK (Feature 3)
          _Baslik('Offline Icerik'),
          _KartItem(
            ikon: Icons.download_rounded,
            baslik: 'Hafiz Indir / Yonet',
            alt: 'Offline dinleme icin hafiz indir',
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HafizDownloadScreen()),
            ),
          ),
          const SizedBox(height: 16),

          // HAKKINDA
          _Baslik('Hakkinda'),
          _KartItem(
            ikon: Icons.info_outline,
            baslik: 'Namaz & Kuran',
            alt: 'Versiyon 2.0.0 - Reklamsiz, ucretsiz',
          ),
          _KartItem(
            ikon: Icons.favorite_outline,
            baslik: 'Gelistirici',
            alt: 'Allah rizasi icin yapilmistir',
          ),
        ],
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  final String metin;
  const _Baslik(this.metin);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(metin, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1a5c38), letterSpacing: 1)),
    );
  }
}

class _KartItem extends StatelessWidget {
  final IconData? ikon;
  final String? emoji;
  final String baslik;
  final String alt;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _KartItem({
    this.ikon,
    this.emoji,
    required this.baslik,
    required this.alt,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
      ),
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: _buildTile(),
            )
          : _buildTile(),
    );
  }

  Widget _buildTile() {
    return ListTile(
      leading: emoji != null
          ? Text(emoji!, style: const TextStyle(fontSize: 24))
          : ikon != null
              ? Icon(ikon, color: const Color(0xFF1a5c38))
              : null,
      title: Text(baslik, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: alt.isNotEmpty ? Text(alt, style: const TextStyle(fontSize: 12, color: Colors.grey)) : null,
      trailing: trailing,
    );
  }
}
