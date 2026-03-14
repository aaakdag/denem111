import 'package:flutter/material.dart';

class ZekatPage extends StatefulWidget {
  const ZekatPage({super.key});

  @override
  State<ZekatPage> createState() => _ZekatPageState();
}

class _ZekatPageState extends State<ZekatPage> {
  final _altinCtrl = TextEditingController();
  final _altinFiyatCtrl = TextEditingController(text: '3000');
  final _gumusCtrl = TextEditingController();
  final _gumusFiyatCtrl = TextEditingController(text: '30');
  final _nakitCtrl = TextEditingController();
  final _borcCtrl = TextEditingController();

  double? _zekatSonuc;
  double? _toplamDeger;
  double? _nisabDeger;
  bool _nisabAsildi = false;

  // Nisab: 80g altın veya 595g gümüş
  static const double _nisabAltinGram = 80.0;
  static const double _nisabGumusGram = 595.0;

  double _parse(String v) => double.tryParse(v.replaceAll(',', '.')) ?? 0;

  void _hesapla() {
    final altinGram = _parse(_altinCtrl.text);
    final altinFiyat = _parse(_altinFiyatCtrl.text);
    final gumusGram = _parse(_gumusCtrl.text);
    final gumusFiyat = _parse(_gumusFiyatCtrl.text);
    final nakit = _parse(_nakitCtrl.text);
    final borc = _parse(_borcCtrl.text);

    final altinDeger = altinGram * altinFiyat;
    final gumusDeger = gumusGram * gumusFiyat;
    final toplam = altinDeger + gumusDeger + nakit - borc;
    final nisabAltinTL = _nisabAltinGram * altinFiyat;
    final nisabGumusTL = _nisabGumusGram * gumusFiyat;
    // Kullanılan nisab: ikisinden düşük olanı (gümüş)
    final nisab = nisabGumusTL < nisabAltinTL && nisabGumusTL > 0
        ? nisabGumusTL
        : nisabAltinTL;

    setState(() {
      _toplamDeger = toplam;
      _nisabDeger = nisab;
      _nisabAsildi = toplam >= nisab && nisab > 0;
      _zekatSonuc = _nisabAsildi ? toplam * 0.025 : 0;
    });
  }

  void _temizle() {
    _altinCtrl.clear();
    _gumusCtrl.clear();
    _nakitCtrl.clear();
    _borcCtrl.clear();
    setState(() {
      _zekatSonuc = null;
      _toplamDeger = null;
    });
  }

  @override
  void dispose() {
    _altinCtrl.dispose();
    _altinFiyatCtrl.dispose();
    _gumusCtrl.dispose();
    _gumusFiyatCtrl.dispose();
    _nakitCtrl.dispose();
    _borcCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zekat Hesaplayıcı',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bilgi kartı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ℹ️  Zekat Nedir?',
                      style: TextStyle(
                          color: Color(0xFFe8c96a),
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(
                    'Zekat, nisab miktarına ulaşan mallın %2,5\'ini ihtiyaç sahiplerine vermektir. '
                    'Nisab: 80g altın veya 595g gümüş değeri.',
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Altın
            _Baslik('Altın'),
            Row(children: [
              Expanded(
                  child: _Alan(_altinCtrl, 'Miktar (gram)', Icons.toll)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Alan(
                      _altinFiyatCtrl, 'Fiyat (TL/gram)', Icons.currency_lira)),
            ]),
            const SizedBox(height: 12),

            // Gümüş
            _Baslik('Gümüş'),
            Row(children: [
              Expanded(
                  child: _Alan(_gumusCtrl, 'Miktar (gram)', Icons.toll)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Alan(
                      _gumusFiyatCtrl, 'Fiyat (TL/gram)', Icons.currency_lira)),
            ]),
            const SizedBox(height: 12),

            // Nakit ve Borç
            _Baslik('Nakit ve Borç'),
            _Alan(_nakitCtrl, 'Nakit, mevduat, alacak (TL)',
                Icons.account_balance_wallet),
            const SizedBox(height: 8),
            _Alan(_borcCtrl, 'Borçlar (TL, düşülür)', Icons.money_off),
            const SizedBox(height: 20),

            // Hesapla butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _hesapla,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5c38),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.calculate, color: Colors.white),
                label: const Text('Zekatımı Hesapla',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),

            // Sonuç
            if (_zekatSonuc != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _nisabAsildi
                      ? const Color(0xFFfff8e7)
                      : (karanlik
                          ? const Color(0xFF1a1a2e)
                          : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _nisabAsildi
                        ? const Color(0xFFc8a84b)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _nisabAsildi
                          ? '🌟 Zekat Farz Olmuştur'
                          : '📊 Nisab Miktarına Ulaşılmadı',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _nisabAsildi
                            ? const Color(0xFF7B3F00)
                            : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SonucSatir('Toplam Varlık',
                        '${_toplamDeger!.toStringAsFixed(0)} TL'),
                    _SonucSatir('Nisab Değeri',
                        '${_nisabDeger!.toStringAsFixed(0)} TL'),
                    if (_nisabAsildi) ...[
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Ödenecek Zekat (%2.5)',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1a5c38))),
                          Text(
                            '${_zekatSonuc!.toStringAsFixed(2)} TL',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1a5c38)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _temizle,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Temizle'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  final String metin;
  const _Baslik(this.metin);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Text(metin,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a5c38),
                letterSpacing: 0.5)),
      );
}

class _Alan extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData ikon;
  const _Alan(this.ctrl, this.hint, this.ikon);
  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: karanlik ? const Color(0xFF1a1a2e) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 5)
        ],
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
          prefixIcon:
              Icon(ikon, size: 18, color: const Color(0xFF1a5c38)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}

class _SonucSatir extends StatelessWidget {
  final String baslik;
  final String deger;
  const _SonucSatir(this.baslik, this.deger);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(baslik,
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(deger,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );
}
