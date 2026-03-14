import 'package:flutter/material.dart';

class DuaPage extends StatefulWidget {
  const DuaPage({super.key});

  @override
  State<DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<DuaPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int? _acik;

  final List<String> _kategoriler = ['Sabah', 'Akşam', 'Yemek', 'Seyahat', 'Diğer'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _kategoriler.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dua Kütüphanesi',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: const Color(0xFFe8c96a),
          unselectedLabelColor: Colors.white60,
          indicatorColor: const Color(0xFFc8a84b),
          tabs: _kategoriler.map((k) => Tab(text: k)).toList(),
          onTap: (_) => setState(() => _acik = null),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _DuaListesi(duas: DuaData.sabah, acik: _acik, onAcik: (i) => setState(() => _acik = i), karanlik: karanlik),
          _DuaListesi(duas: DuaData.aksam, acik: _acik, onAcik: (i) => setState(() => _acik = i), karanlik: karanlik),
          _DuaListesi(duas: DuaData.yemek, acik: _acik, onAcik: (i) => setState(() => _acik = i), karanlik: karanlik),
          _DuaListesi(duas: DuaData.seyahat, acik: _acik, onAcik: (i) => setState(() => _acik = i), karanlik: karanlik),
          _DuaListesi(duas: DuaData.diger, acik: _acik, onAcik: (i) => setState(() => _acik = i), karanlik: karanlik),
        ],
      ),
    );
  }
}

class _DuaListesi extends StatelessWidget {
  final List<Map<String, String>> duas;
  final int? acik;
  final void Function(int?) onAcik;
  final bool karanlik;
  const _DuaListesi(
      {required this.duas,
      required this.acik,
      required this.onAcik,
      required this.karanlik});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: duas.length,
      itemBuilder: (_, i) {
        final dua = duas[i];
        final isAcik = acik == i;
        return GestureDetector(
          onTap: () => onAcik(isAcik ? null : i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isAcik
                  ? const Color(0xFF0d3a22)
                  : (karanlik ? const Color(0xFF1a1a2e) : Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: isAcik
                  ? Border.all(color: const Color(0xFFc8a84b), width: 1)
                  : null,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05), blurRadius: 6)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık satırı
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isAcik
                              ? const Color(0xFFc8a84b).withOpacity(0.2)
                              : const Color(0xFF1a5c38).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(dua['emoji'] ?? '🤲',
                            style: const TextStyle(fontSize: 20)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          dua['baslik']!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isAcik
                                ? const Color(0xFFe8c96a)
                                : (karanlik
                                    ? Colors.white
                                    : const Color(0xFF1a2e1e)),
                          ),
                        ),
                      ),
                      Icon(
                        isAcik
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: isAcik
                            ? const Color(0xFFe8c96a)
                            : Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                ),
                // Genişletilmiş içerik
                if (isAcik) ...[
                  const Divider(
                      height: 1, color: Color(0xFFc8a84b), indent: 14, endIndent: 14),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Arapça
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            dua['ar']!,
                            style: const TextStyle(
                              fontSize: 22,
                              fontFamily: 'serif',
                              color: Color(0xFFf5e6b0),
                              height: 2.0,
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Transliteration
                        Text(
                          dua['trans']!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFaaaaaa),
                            fontStyle: FontStyle.italic,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Türkçe
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFc8a84b).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '"${dua['tr']}"',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFFe8c96a),
                              height: 1.6,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        if (dua['kaynak'] != null) ...[
                          const SizedBox(height: 8),
                          Text('— ${dua['kaynak']}',
                              style: const TextStyle(
                                  fontSize: 11, color: Color(0xFFc8a84b))),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class DuaData {
  static const List<Map<String, String>> sabah = [
    {
      'emoji': '🌅',
      'baslik': 'Sabah Uyanma Duası',
      'ar': 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      'trans': 'Elhamdu lillahillezi ahyana ba\'de ma ematena ve ileyhin-nuşur.',
      'tr': 'Öldürdükten sonra bizi dirilten ve dönüş O\'nadır olan Allah\'a hamdolsun.',
      'kaynak': 'Buhari',
    },
    {
      'emoji': '☀️',
      'baslik': 'Sabah Duası',
      'ar': 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
      'trans': 'Allahümme bike asbahna ve bike emseyna ve bike nahya ve bike nemutü ve ileyken-nüşur.',
      'tr': 'Allah\'ım, seninle sabaha, seninle akşama girdik. Seninle yaşar, seninle ölürüz. Dönüş sanadır.',
      'kaynak': 'Tirmizi',
    },
    {
      'emoji': '🛡️',
      'baslik': 'Sabah Korunma Duası',
      'ar': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      'trans': 'Bismillahillezi la yadurru measmihi şey\'ün fil ardi ve la fis-semai ve hüves-semiul alim.',
      'tr': 'İsmiyle birlikte ne yerde ne gökte hiçbir şeyin zarar veremeyeceği Allah\'ın adıyla. O işiten ve bilendir.',
      'kaynak': 'Ebu Davud',
    },
  ];

  static const List<Map<String, String>> aksam = [
    {
      'emoji': '🌙',
      'baslik': 'Akşam Duası',
      'ar': 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
      'trans': 'Allahümme bike emseyna ve bike asbahna ve bike nahya ve bike nemutü ve ileykel-masir.',
      'tr': 'Allah\'ım, seninle akşama, seninle sabaha girdik. Seninle yaşar, seninle ölürüz. Dönüş sanadır.',
      'kaynak': 'Tirmizi',
    },
    {
      'emoji': '😴',
      'baslik': 'Uyku Duası',
      'ar': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      'trans': 'Bismikellahümme emutü ve ahya.',
      'tr': 'Allah\'ım, senin adınla ölür (uyur) ve dirilirim (uyanırım).',
      'kaynak': 'Buhari',
    },
    {
      'emoji': '🌟',
      'baslik': 'Seyyidül İstiğfar',
      'ar': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ',
      'trans': 'Allahümme ente rabbi la ilahe illa ente halakteni ve ene abdüke.',
      'tr': 'Allah\'ım! Sen benim Rabbimsin. Senden başka ilah yoktur. Sen beni yarattın ve ben senin kulunum.',
      'kaynak': 'Buhari',
    },
  ];

  static const List<Map<String, String>> yemek = [
    {
      'emoji': '🍽️',
      'baslik': 'Yemek Öncesi',
      'ar': 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
      'trans': 'Bismillahi ve ala berekâtillah.',
      'tr': 'Allah\'ın adıyla ve Allah\'ın berekatiyle (yiyorum).',
      'kaynak': 'Ebu Davud',
    },
    {
      'emoji': '🙏',
      'baslik': 'Yemek Sonrası',
      'ar': 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مِنَ الْمُسْلِمِينَ',
      'trans': 'Elhamdü lillahillezi et\'amena ve sekana ve cealena minel-müslimin.',
      'tr': 'Bizi yediren, içiren ve müslümanlardan kılan Allah\'a hamdolsun.',
      'kaynak': 'Tirmizi',
    },
    {
      'emoji': '💧',
      'baslik': 'Su İçerken',
      'ar': 'بِسْمِ اللَّهِ',
      'trans': 'Bismillah.',
      'tr': 'Allah\'ın adıyla.',
      'kaynak': 'Sünnet',
    },
  ];

  static const List<Map<String, String>> seyahat = [
    {
      'emoji': '✈️',
      'baslik': 'Yolculuk Duası',
      'ar': 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      'trans': 'Sübhanellezi sahhara lena haza ve ma künna lehu mukrinine ve inna ila rabbina lemünkalibun.',
      'tr': 'Bunu bize boyun eğdireni tesbih ederiz. Yoksa biz buna güç yetiremezdik. Şüphesiz biz Rabbimize döneceğiz.',
      'kaynak': 'Kuran, Zuhruf 13-14',
    },
    {
      'emoji': '🏠',
      'baslik': 'Eve Girerken',
      'ar': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَوْلِجِ وَخَيْرَ الْمَخْرَجِ',
      'trans': 'Allahümme inni es\'elüke hayrel mevlici ve hayrel mahrac.',
      'tr': 'Allah\'ım, girişin ve çıkışın hayırlısını senden istiyorum.',
      'kaynak': 'Ebu Davud',
    },
    {
      'emoji': '🚗',
      'baslik': 'Araca Binerken',
      'ar': 'بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا',
      'trans': 'Bismillah, elhamdülillah, sübhanellezi sahhara lena haza.',
      'tr': 'Allah\'ın adıyla, Allah\'a hamdolsun. Bunu bize boyun eğdireni tesbih ederiz.',
      'kaynak': 'Tirmizi',
    },
  ];

  static const List<Map<String, String>> diger = [
    {
      'emoji': '🤲',
      'baslik': 'Sıkıntı Duası',
      'ar': 'اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
      'trans': 'Allahümme rahmeteke ercu fela tekilni ila nefsi tarfete ayn.',
      'tr': 'Allah\'ım, rahmetini umuyorum. Göz kırpacak kadar bile beni nefsimle baş başa bırakma.',
      'kaynak': 'Ebu Davud',
    },
    {
      'emoji': '💪',
      'baslik': 'Güç ve Yardım Duası',
      'ar': 'اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا',
      'trans': 'Allahümme la sahle illa ma cealtehü sahlen ve ente tec\'alül hazne iza şi\'te sahla.',
      'tr': 'Allah\'ım, senin kolaylaştırdığın dışında hiçbir şey kolay değildir. Sen dilediğinde zorluğu da kolaylaştırırsın.',
      'kaynak': 'İbn Hibban',
    },
    {
      'emoji': '🌙',
      'baslik': 'İstihare Duası',
      'ar': 'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ',
      'trans': 'Allahümme inni estahiruke bi\'ilmike ve estakdiruke bikudretike.',
      'tr': 'Allah\'ım, ilminle senden hayır diliyorum, kudretinle senden güç istiyorum.',
      'kaynak': 'Buhari',
    },
    {
      'emoji': '📿',
      'baslik': 'Tesbih',
      'ar': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ سُبْحَانَ اللَّهِ الْعَظِيمِ',
      'trans': 'Sübhanallahi ve bihamdihi, sübhanallahil azim.',
      'tr': 'Allah\'ı hamdıyla tesbih ederim. Büyük olan Allah\'ı tesbih ederim.',
      'kaynak': 'Buhari',
    },
  ];
}
