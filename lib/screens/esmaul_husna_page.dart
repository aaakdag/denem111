import 'package:flutter/material.dart';

class EsmaulHusnaPage extends StatefulWidget {
  const EsmaulHusnaPage({super.key});

  @override
  State<EsmaulHusnaPage> createState() => _EsmaulHusnaPageState();
}

class _EsmaulHusnaPageState extends State<EsmaulHusnaPage> {
  int? _acik;
  final TextEditingController _ara = TextEditingController();
  List<Map<String, String>> _liste = EsmaulHusnaData.isimler;

  void _filtrele(String q) {
    setState(() {
      _liste = EsmaulHusnaData.isimler.where((n) {
        final q2 = q.toLowerCase();
        return n['tr']!.toLowerCase().contains(q2) ||
            n['trans']!.toLowerCase().contains(q2) ||
            n['ar']!.contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Esmaü\'l-Hüsna',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _ara,
              onChanged: _filtrele,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'İsim ara...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)]),
            ),
            child: const Text(
              'Allah\'ın 99 Güzel İsmi',
              style: TextStyle(
                  color: Color(0xFFe8c96a),
                  fontSize: 14,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _liste.length,
              itemBuilder: (context, i) {
                final isim = _liste[i];
                final no = int.tryParse(isim['no'] ?? '0') ?? 0;
                final acik = _acik == no;
                return GestureDetector(
                  onTap: () => setState(() => _acik = acik ? null : no),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: acik
                          ? const Color(0xFF0d3a22)
                          : (karanlik
                              ? const Color(0xFF1a1a2e)
                              : Colors.white),
                      borderRadius: BorderRadius.circular(12),
                      border: acik
                          ? Border.all(
                              color: const Color(0xFFc8a84b), width: 1)
                          : null,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5)
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [
                                    Color(0xFF1a5c38),
                                    Color(0xFF2e9e55)
                                  ]),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    isim['no']!,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isim['trans']!,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: acik
                                              ? const Color(0xFFe8c96a)
                                              : (karanlik
                                                  ? Colors.white
                                                  : const Color(0xFF1a2e1e))),
                                    ),
                                    Text(
                                      isim['tr']!,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: acik
                                              ? Colors.white70
                                              : Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                isim['ar']!,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontFamily: 'serif',
                                  color: acik
                                      ? const Color(0xFFe8c96a)
                                      : const Color(0xFF1a5c38),
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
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

class EsmaulHusnaData {
  static const List<Map<String, String>> isimler = [
    {'no': '1', 'ar': 'الرَّحْمَن', 'trans': 'Ar-Rahman', 'tr': 'Sonsuz Merhametli'},
    {'no': '2', 'ar': 'الرَّحِيم', 'trans': 'Ar-Rahim', 'tr': 'Daima Bağışlayan'},
    {'no': '3', 'ar': 'الْمَلِك', 'trans': 'Al-Malik', 'tr': 'Mülkün Gerçek Sahibi'},
    {'no': '4', 'ar': 'الْقُدُّوس', 'trans': 'Al-Quddus', 'tr': 'Her Kusurdan Münezzeh'},
    {'no': '5', 'ar': 'السَّلَام', 'trans': 'As-Salam', 'tr': 'Esenlik Kaynağı'},
    {'no': '6', 'ar': 'الْمُؤْمِن', 'trans': 'Al-Mu\'min', 'tr': 'Güven ve Eman Veren'},
    {'no': '7', 'ar': 'الْمُهَيْمِن', 'trans': 'Al-Muhaimin', 'tr': 'Gözetip Koruyan'},
    {'no': '8', 'ar': 'الْعَزِيز', 'trans': 'Al-Aziz', 'tr': 'Güçlü ve Galip'},
    {'no': '9', 'ar': 'الْجَبَّار', 'trans': 'Al-Jabbar', 'tr': 'İradesini Yürüten'},
    {'no': '10', 'ar': 'الْمُتَكَبِّر', 'trans': 'Al-Mutakabbir', 'tr': 'Büyüklükte Eşsiz'},
    {'no': '11', 'ar': 'الْخَالِق', 'trans': 'Al-Khaliq', 'tr': 'Her Şeyi Yaratan'},
    {'no': '12', 'ar': 'الْبَارِئ', 'trans': 'Al-Bari\'', 'tr': 'Yoktan Var Eden'},
    {'no': '13', 'ar': 'الْمُصَوِّر', 'trans': 'Al-Musawwir', 'tr': 'Şekil Veren'},
    {'no': '14', 'ar': 'الْغَفَّار', 'trans': 'Al-Ghaffar', 'tr': 'Çok Bağışlayan'},
    {'no': '15', 'ar': 'الْقَهَّار', 'trans': 'Al-Qahhar', 'tr': 'Her Şeye Hakim'},
    {'no': '16', 'ar': 'الْوَهَّاب', 'trans': 'Al-Wahhab', 'tr': 'Karşılıksız Veren'},
    {'no': '17', 'ar': 'الرَّزَّاق', 'trans': 'Ar-Razzaq', 'tr': 'Rızık Veren'},
    {'no': '18', 'ar': 'الْفَتَّاح', 'trans': 'Al-Fattah', 'tr': 'Her Şeyi Açan'},
    {'no': '19', 'ar': 'الْعَلِيم', 'trans': 'Al-\'Alim', 'tr': 'Her Şeyi Bilen'},
    {'no': '20', 'ar': 'الْقَابِض', 'trans': 'Al-Qabid', 'tr': 'Tutan, Daraltan'},
    {'no': '21', 'ar': 'الْبَاسِط', 'trans': 'Al-Basit', 'tr': 'Genişleten'},
    {'no': '22', 'ar': 'الْخَافِض', 'trans': 'Al-Khafid', 'tr': 'Alçaltan'},
    {'no': '23', 'ar': 'الرَّافِع', 'trans': 'Ar-Rafi\'', 'tr': 'Yükselten'},
    {'no': '24', 'ar': 'الْمُعِزّ', 'trans': 'Al-Mu\'izz', 'tr': 'İzzet Veren'},
    {'no': '25', 'ar': 'الْمُذِلّ', 'trans': 'Al-Mudhill', 'tr': 'Zillete Düşüren'},
    {'no': '26', 'ar': 'السَّمِيع', 'trans': 'As-Sami\'', 'tr': 'Her Şeyi İşiten'},
    {'no': '27', 'ar': 'الْبَصِير', 'trans': 'Al-Basir', 'tr': 'Her Şeyi Gören'},
    {'no': '28', 'ar': 'الْحَكَم', 'trans': 'Al-Hakam', 'tr': 'Haklı Hükmeden'},
    {'no': '29', 'ar': 'الْعَدْل', 'trans': 'Al-\'Adl', 'tr': 'Çok Adaletli'},
    {'no': '30', 'ar': 'اللَّطِيف', 'trans': 'Al-Latif', 'tr': 'Her Şeyin İnceliğini Bilen'},
    {'no': '31', 'ar': 'الْخَبِير', 'trans': 'Al-Khabir', 'tr': 'Her Şeyden Haberdar'},
    {'no': '32', 'ar': 'الْحَلِيم', 'trans': 'Al-Halim', 'tr': 'Yumuşak Huylu'},
    {'no': '33', 'ar': 'الْعَظِيم', 'trans': 'Al-\'Azim', 'tr': 'Ulu ve Büyük'},
    {'no': '34', 'ar': 'الْغَفُور', 'trans': 'Al-Ghafur', 'tr': 'Çok Bağışlayan'},
    {'no': '35', 'ar': 'الشَّكُور', 'trans': 'Ash-Shakur', 'tr': 'Şükrü Karşılıklandıran'},
    {'no': '36', 'ar': 'الْعَلِيّ', 'trans': 'Al-\'Ali', 'tr': 'Çok Yüce'},
    {'no': '37', 'ar': 'الْكَبِير', 'trans': 'Al-Kabir', 'tr': 'Büyük'},
    {'no': '38', 'ar': 'الْحَفِيظ', 'trans': 'Al-Hafiz', 'tr': 'Her Şeyi Koruyan'},
    {'no': '39', 'ar': 'الْمُقِيت', 'trans': 'Al-Muqit', 'tr': 'Her Şeye Güç Yetiren'},
    {'no': '40', 'ar': 'الْحَسِيب', 'trans': 'Al-Hasib', 'tr': 'Hesap Tutan'},
    {'no': '41', 'ar': 'الْجَلِيل', 'trans': 'Al-Jalil', 'tr': 'Celal Sahibi'},
    {'no': '42', 'ar': 'الْكَرِيم', 'trans': 'Al-Karim', 'tr': 'Cömert ve Kerem Sahibi'},
    {'no': '43', 'ar': 'الرَّقِيب', 'trans': 'Ar-Raqib', 'tr': 'Her Şeyi Gözetleyen'},
    {'no': '44', 'ar': 'الْمُجِيب', 'trans': 'Al-Mujib', 'tr': 'Duaları Kabul Eden'},
    {'no': '45', 'ar': 'الْوَاسِع', 'trans': 'Al-Wasi\'', 'tr': 'Her Yere Ulaşan'},
    {'no': '46', 'ar': 'الْحَكِيم', 'trans': 'Al-Hakim', 'tr': 'Her İşi Hikmetli'},
    {'no': '47', 'ar': 'الْوَدُود', 'trans': 'Al-Wadud', 'tr': 'Kullarını Seven'},
    {'no': '48', 'ar': 'الْمَجِيد', 'trans': 'Al-Majid', 'tr': 'Şanı Büyük'},
    {'no': '49', 'ar': 'الْبَاعِث', 'trans': 'Al-Ba\'ith', 'tr': 'Ölüleri Dirilten'},
    {'no': '50', 'ar': 'الشَّهِيد', 'trans': 'Ash-Shahid', 'tr': 'Her Şeye Şahit'},
    {'no': '51', 'ar': 'الْحَق', 'trans': 'Al-Haqq', 'tr': 'Mutlak Gerçek'},
    {'no': '52', 'ar': 'الْوَكِيل', 'trans': 'Al-Wakil', 'tr': 'İşleri Tedbirli Yöneten'},
    {'no': '53', 'ar': 'الْقَوِيّ', 'trans': 'Al-Qawi', 'tr': 'Güçlü'},
    {'no': '54', 'ar': 'الْمَتِين', 'trans': 'Al-Matin', 'tr': 'Sağlam ve Kuvvetli'},
    {'no': '55', 'ar': 'الْوَلِيّ', 'trans': 'Al-Wali', 'tr': 'Dost ve Yardımcı'},
    {'no': '56', 'ar': 'الْحَمِيد', 'trans': 'Al-Hamid', 'tr': 'Her Türlü Hamd\'e Layık'},
    {'no': '57', 'ar': 'الْمُحْصِي', 'trans': 'Al-Muhsi', 'tr': 'Her Şeyi Sayan'},
    {'no': '58', 'ar': 'الْمُبْدِئ', 'trans': 'Al-Mubdi\'', 'tr': 'İlk Yaratan'},
    {'no': '59', 'ar': 'الْمُعِيد', 'trans': 'Al-Mu\'id', 'tr': 'Tekrar Yaratan'},
    {'no': '60', 'ar': 'الْمُحْيِي', 'trans': 'Al-Muhyi', 'tr': 'Dirilten'},
    {'no': '61', 'ar': 'الْمُمِيت', 'trans': 'Al-Mumit', 'tr': 'Öldüren'},
    {'no': '62', 'ar': 'الْحَيّ', 'trans': 'Al-Hayy', 'tr': 'Diri ve Ezeli'},
    {'no': '63', 'ar': 'الْقَيُّوم', 'trans': 'Al-Qayyum', 'tr': 'Her Şeyi Ayakta Tutan'},
    {'no': '64', 'ar': 'الْوَاجِد', 'trans': 'Al-Wajid', 'tr': 'İstediğini Bulan'},
    {'no': '65', 'ar': 'الْمَاجِد', 'trans': 'Al-Majid', 'tr': 'Şanlı ve Yüce'},
    {'no': '66', 'ar': 'الْوَاحِد', 'trans': 'Al-Wahid', 'tr': 'Tek'},
    {'no': '67', 'ar': 'الْأَحَد', 'trans': 'Al-Ahad', 'tr': 'Bir ve Tek'},
    {'no': '68', 'ar': 'الصَّمَد', 'trans': 'As-Samad', 'tr': 'Her Şey O\'na Muhtaç'},
    {'no': '69', 'ar': 'الْقَادِر', 'trans': 'Al-Qadir', 'tr': 'Her Şeye Gücü Yeten'},
    {'no': '70', 'ar': 'الْمُقْتَدِر', 'trans': 'Al-Muqtadir', 'tr': 'İstediğini Yapan'},
    {'no': '71', 'ar': 'الْمُقَدِّم', 'trans': 'Al-Muqaddim', 'tr': 'Öne Geçiren'},
    {'no': '72', 'ar': 'الْمُؤَخِّر', 'trans': 'Al-Mu\'akhkhir', 'tr': 'Arkaya Bırakan'},
    {'no': '73', 'ar': 'الْأَوَّل', 'trans': 'Al-Awwal', 'tr': 'İlk'},
    {'no': '74', 'ar': 'الْآخِر', 'trans': 'Al-Akhir', 'tr': 'Son'},
    {'no': '75', 'ar': 'الظَّاهِر', 'trans': 'Az-Zahir', 'tr': 'Açık ve Aşikar'},
    {'no': '76', 'ar': 'الْبَاطِن', 'trans': 'Al-Batin', 'tr': 'Her Şeyin İçini Bilen'},
    {'no': '77', 'ar': 'الْوَالِي', 'trans': 'Al-Wali', 'tr': 'Her Şeyi Yöneten'},
    {'no': '78', 'ar': 'الْمُتَعَالِي', 'trans': 'Al-Muta\'ali', 'tr': 'Yüceler Yücesi'},
    {'no': '79', 'ar': 'الْبَرّ', 'trans': 'Al-Barr', 'tr': 'İyilik Yapan'},
    {'no': '80', 'ar': 'التَّوَّاب', 'trans': 'At-Tawwab', 'tr': 'Tevbeleri Kabul Eden'},
    {'no': '81', 'ar': 'الْمُنْتَقِم', 'trans': 'Al-Muntaqim', 'tr': 'Adaletli Cezalandıran'},
    {'no': '82', 'ar': 'الْعَفُوّ', 'trans': 'Al-\'Afuw', 'tr': 'Affeden'},
    {'no': '83', 'ar': 'الرَّؤُوف', 'trans': 'Ar-Ra\'uf', 'tr': 'Çok Şefkatli'},
    {'no': '84', 'ar': 'مَالِكُ الْمُلْك', 'trans': 'Malik-ul-Mulk', 'tr': 'Mülkün Ebedi Sahibi'},
    {'no': '85', 'ar': 'ذُو الْجَلَالِ وَالْإِكْرَام', 'trans': 'Dhul-Jalali wal-Ikram', 'tr': 'Celal ve İkram Sahibi'},
    {'no': '86', 'ar': 'الْمُقْسِط', 'trans': 'Al-Muqsit', 'tr': 'Adaletle Davranan'},
    {'no': '87', 'ar': 'الْجَامِع', 'trans': 'Al-Jami\'', 'tr': 'Her Şeyi Bir Araya Getiren'},
    {'no': '88', 'ar': 'الْغَنِيّ', 'trans': 'Al-Ghani', 'tr': 'Hiçbir Şeye Muhtaç Olmayan'},
    {'no': '89', 'ar': 'الْمُغْنِي', 'trans': 'Al-Mughni', 'tr': 'Zengin Eden'},
    {'no': '90', 'ar': 'الْمَانِع', 'trans': 'Al-Mani\'', 'tr': 'Engelleyen'},
    {'no': '91', 'ar': 'الضَّارّ', 'trans': 'Ad-Darr', 'tr': 'Zarar Veren'},
    {'no': '92', 'ar': 'النَّافِع', 'trans': 'An-Nafi\'', 'tr': 'Fayda Veren'},
    {'no': '93', 'ar': 'النُّور', 'trans': 'An-Nur', 'tr': 'Her Şeyi Aydınlatan Nur'},
    {'no': '94', 'ar': 'الْهَادِي', 'trans': 'Al-Hadi', 'tr': 'Doğru Yolu Gösteren'},
    {'no': '95', 'ar': 'الْبَدِيع', 'trans': 'Al-Badi\'', 'tr': 'Eşsiz Yaratan'},
    {'no': '96', 'ar': 'الْبَاقِي', 'trans': 'Al-Baqi', 'tr': 'Kalıcı ve Ebedi'},
    {'no': '97', 'ar': 'الْوَارِث', 'trans': 'Al-Warith', 'tr': 'Her Şeyin Mirasçısı'},
    {'no': '98', 'ar': 'الرَّشِيد', 'trans': 'Ar-Rashid', 'tr': 'Doğru Yola İleten'},
    {'no': '99', 'ar': 'الصَّبُور', 'trans': 'As-Sabur', 'tr': 'Çok Sabırlı'},
  ];
}
