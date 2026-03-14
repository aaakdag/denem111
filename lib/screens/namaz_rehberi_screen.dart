import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NamazRehberiScreen extends StatefulWidget {
  const NamazRehberiScreen({super.key});

  @override
  State<NamazRehberiScreen> createState() => _NamazRehberiScreenState();
}

class _NamazRehberiScreenState extends State<NamazRehberiScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _namazlar = ['Sabah', 'Ogle', 'Ikindi', 'Aksam', 'Yatsi'];
  static const _rekatSayilari = [2, 4, 4, 3, 4];
  static const _sunnetBilgi = [
    '2 rekat sunnet + 2 rekat farz',
    '4 rekat ilk sunnet + 4 rekat farz + 2 rekat son sunnet',
    '4 rekat farz',
    '3 rekat farz + 2 rekat sunnet',
    '4 rekat ilk sunnet + 4 rekat farz + 2 rekat vitir',
  ];

  static const _subhaneke =
      'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلَا إِلَهَ غَيْرُكَ';
  static const _subhanekeTr =
      "Subhaneke'l-lahumme ve bi hamdike ve tebareke'smuke ve teala cedduke ve la ilahe gayruk.";
  static const _subhanekeMeal =
      'Allah\'im! Sen her turlu noksanliktan uzaksin. Sana hamdederim. Senin ismin mubarektir, sanlilign yucedir, senden baska ilah yoktur.';

  static const _fatiha =
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ';
  static const _fatihaOkunus =
      "Bismillahirrahmanirrahim. Elhamdulillahi rabbi'l-alemin. Errahmanirrahim. Maliki yevmi'd-din. İyyake na'budu ve iyyake neste'in. İhdina's-sirata'l-mustekim. Sirata'l-leziyne en'amte aleyhim gayri'l-magdubi aleyhim ve le'd-dallin.";

  static const _ruku = 'سُبْحَانَ رَبِّيَ الْعَظِيمِ';
  static const _rukuTr = 'Subhane Rabbiyel-Azim. (3 defa)';
  static const _rukuMeal = 'Yuce Rabbimi tenzih ederim.';

  static const _secde = 'سُبْحَانَ رَبِّيَ الْأَعْلَى';
  static const _secdeTr = 'Subhane Rabbiyel-Ala. (3 defa)';
  static const _secdeMeal = 'En yuce Rabbimi tenzih ederim.';

  static const _ettehiyyat =
      'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ';
  static const _ettehiyyatTr =
      "Et-tahiyyatu lillahi ve's-salavatu ve't-tayyibat. Es-selamu aleyke eyyuhe'n-nebiyyu ve rahmetullahi ve berekatuh. Es-selamu aleyna ve ala ibadillahi's-salihin. Eshedu en la ilahe illallah ve eshedu enne Muhammeden abduhu ve resuluh.";
  static const _ettehiyyatMeal =
      "Dil ile, beden ve mal ile yapilan ibadetlerin tumü Allah'a mahsustur. Ey Peygamber! Allah'in selami, rahmeti ve bereketi senin uzerine olsun. Selam bizim uzerimize ve Allah'in salih kullari uzerine olsun. Sehadet ederim ki Allah'tan baska ilah yoktur ve sehadet ederim ki Muhammed, O'nun kulu ve resulüdür.";

  static const _salli =
      'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ';
  static const _salliTr =
      "Allahumme salli ala Muhammadin ve ala ali Muhammed. Kema salleyte ala İbrahime ve ala ali İbrahim. İnneke Hamidun Mecid.";

  static const _barik =
      'اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ';
  static const _barikTr =
      "Allahumme barik ala Muhammadin ve ala ali Muhammed. Kema barekte ala İbrahime ve ala ali İbrahim. İnneke Hamidun Mecid.";

  static const _rabbenaMeal =
      "Rabbimiz! Bize dunyada iyilik ver, ahirette de iyilik ver ve bizi atesin azabindan koru.";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _namazlar.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: karanlik ? const Color(0xFF0f0f1a) : const Color(0xFFF2F2F7),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0d3a22), Color(0xFF1a5c38)],
            ),
          ),
        ),
        title: const Text(
          'Namaz Rehberi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFe8c96a)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: const Color(0xFFc8a84b),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: _namazlar.map((n) => Tab(text: n)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(_namazlar.length, (i) => _NamazDetail(
          namazAdi: _namazlar[i],
          rekatSayisi: _rekatSayilari[i],
          sunnetBilgi: _sunnetBilgi[i],
          subhaneke: _subhaneke,
          subhanekeTr: _subhanekeTr,
          subhanekeMeal: _subhanekeMeal,
          fatiha: _fatiha,
          fatihaOkunus: _fatihaOkunus,
          ruku: _ruku,
          rukuTr: _rukuTr,
          rukuMeal: _rukuMeal,
          secde: _secde,
          secdeTr: _secdeTr,
          secdeMeal: _secdeMeal,
          ettehiyyat: _ettehiyyat,
          ettehiyyatTr: _ettehiyyatTr,
          ettehiyyatMeal: _ettehiyyatMeal,
          salli: _salli,
          salliTr: _salliTr,
          barik: _barik,
          barikTr: _barikTr,
          rabbenaMeal: _rabbenaMeal,
          karanlik: karanlik,
        )),
      ),
    );
  }
}

class _NamazDetail extends StatelessWidget {
  final String namazAdi;
  final int rekatSayisi;
  final String sunnetBilgi;
  final String subhaneke;
  final String subhanekeTr;
  final String subhanekeMeal;
  final String fatiha;
  final String fatihaOkunus;
  final String ruku;
  final String rukuTr;
  final String rukuMeal;
  final String secde;
  final String secdeTr;
  final String secdeMeal;
  final String ettehiyyat;
  final String ettehiyyatTr;
  final String ettehiyyatMeal;
  final String salli;
  final String salliTr;
  final String barik;
  final String barikTr;
  final String rabbenaMeal;
  final bool karanlik;

  const _NamazDetail({
    required this.namazAdi,
    required this.rekatSayisi,
    required this.sunnetBilgi,
    required this.subhaneke,
    required this.subhanekeTr,
    required this.subhanekeMeal,
    required this.fatiha,
    required this.fatihaOkunus,
    required this.ruku,
    required this.rukuTr,
    required this.rukuMeal,
    required this.secde,
    required this.secdeTr,
    required this.secdeMeal,
    required this.ettehiyyat,
    required this.ettehiyyatTr,
    required this.ettehiyyatMeal,
    required this.salli,
    required this.salliTr,
    required this.barik,
    required this.barikTr,
    required this.rabbenaMeal,
    required this.karanlik,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = karanlik ? const Color(0xFF1C1C1E) : Colors.white;
    final primaryText = karanlik ? Colors.white : const Color(0xFF1C1C1E);

    final steps = [
      _Step(
        no: 1,
        ikon: '🤲',
        baslik: 'Niyet',
        aciklama: '$namazAdi namazina niyet ettim diyerek kalp ile niyet edilir. Dil ile soylenmesi sunnettur.',
        arDua: null,
        trOkunus: null,
        meal: null,
      ),
      _Step(
        no: 2,
        ikon: '☝️',
        baslik: 'Iftitah Tekbiri',
        aciklama: 'Elleri kulaklara kadar kaldirip "Allahu Ekber" denir. Namaz baslar.',
        arDua: 'اللَّهُ أَكْبَرُ',
        trOkunus: 'Allahu Ekber',
        meal: 'Allah en buyuktur.',
      ),
      _Step(
        no: 3,
        ikon: '🧎',
        baslik: 'Kiyam - Subhaneke',
        aciklama: 'Ayakta durulur. Eller baglanir. Subhaneke duasi okunur (sadece ilk rekatta).',
        arDua: subhaneke,
        trOkunus: subhanekeTr,
        meal: subhanekeMeal,
      ),
      _Step(
        no: 4,
        ikon: '📖',
        baslik: 'Kirat - Fatiha',
        aciklama: 'Euzu-besmele cekilir, ardindan Fatiha Suresi okunur.',
        arDua: fatiha,
        trOkunus: fatihaOkunus,
        meal: null,
      ),
      _Step(
        no: 5,
        ikon: '📖',
        baslik: 'Kirat - Sure / Ayet',
        aciklama: 'Fatiha\'dan sonra baska bir sure veya en az 3 ayet okunur (ilk 2 rekatta).',
        arDua: null,
        trOkunus: null,
        meal: 'Herhangi bir sure veya ayet okunabilir. Mesela Ihlas, Felak, Nas sureleri.',
      ),
      _Step(
        no: 6,
        ikon: '🙇',
        baslik: 'Ruku',
        aciklama: '"Allahu Ekber" denerek ruku yapilir, eller dizlere konur. En az 3 kez tesbih getirilir.',
        arDua: ruku,
        trOkunus: rukuTr,
        meal: rukuMeal,
      ),
      _Step(
        no: 7,
        ikon: '⬆️',
        baslik: 'Rukudan Kalkis',
        aciklama: 'Rukudan dogrulurken "Semiallahu limen hamideh" denir. Ayakta "Rabbena lekel hamd" eklenir.',
        arDua: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ ۝ رَبَّنَا لَكَ الْحَمْدُ',
        trOkunus: 'Semiallahu limen hamideh. Rabbena ve lekel hamd.',
        meal: 'Allah, O\'na hamd edeni isitti. Rabbimiz! Hamd yalnizca sanadir.',
      ),
      _Step(
        no: 8,
        ikon: '🙏',
        baslik: 'Birinci Secde',
        aciklama: '"Allahu Ekber" diyerek secdeye gidilir. Altin, burnun ve ayin yere degmesi gerekir.',
        arDua: secde,
        trOkunus: secdeTr,
        meal: secdeMeal,
      ),
      _Step(
        no: 9,
        ikon: '🧘',
        baslik: 'Secdeler Arasi Oturuş',
        aciklama: '"Allahu Ekber" diyerek dogrulunur, kisa sure oturulur, sonra tekrar secdeye gidilir.',
        arDua: 'رَبِّ اغْفِرْ لِي',
        trOkunus: "Rabbigfirli",
        meal: 'Rabbim! Beni bagisla.',
      ),
      _Step(
        no: 10,
        ikon: '🙏',
        baslik: 'Ikinci Secde',
        aciklama: 'Yine "Allahu Ekber" ile secdeye gidilir ve ayni tesbihler getirilir.',
        arDua: secde,
        trOkunus: secdeTr,
        meal: secdeMeal,
      ),
      _Step(
        no: 11,
        ikon: '🪑',
        baslik: 'Ka\'de (Oturuş) - Ettehiyyat',
        aciklama: 'Son rekatta veya 2. rekatta oturulur. Ettehiyyat okunur.',
        arDua: ettehiyyat,
        trOkunus: ettehiyyatTr,
        meal: ettehiyyatMeal,
      ),
      _Step(
        no: 12,
        ikon: '☮️',
        baslik: 'Salli-Barik Dualari',
        aciklama: 'Ettehiyyat\'tan sonra Salli ve Barik dualari okunur (son oturusta).',
        arDua: '$salli\n\n$barik',
        trOkunus: '$salliTr\n\n$barikTr',
        meal: 'Hz. Muhammed\'e ve Ibrahim\'e salat ve selam.',
      ),
      _Step(
        no: 13,
        ikon: '🌍',
        baslik: 'Rabbena Dualari',
        aciklama: 'Salli-Barik\'ten sonra Rabbena dualari okunur.',
        arDua: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        trOkunus: "Rabbena atina fi'd-dunya haseneten ve fi'l-ahireti haseneten ve kina azaben-nar.",
        meal: rabbenaMeal,
      ),
      _Step(
        no: 14,
        ikon: '👈👉',
        baslik: 'Selam',
        aciklama: 'Once saga, sonra sola bas cevrilir. "Es-selamu aleykum ve rahmetullah" denir. Namaz tamamlanir.',
        arDua: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        trOkunus: "Es-selamu aleykum ve rahmetullah",
        meal: "Allah'in selami ve rahmeti uzerinize olsun.",
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Namaz bilgi kartı
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1a5c38), Color(0xFF0d3a22)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$namazAdi Namazi',
                  style: GoogleFonts.fraunces(
                    color: const Color(0xFFc8a84b),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sunnetBilgi,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFc8a84b).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$rekatSayisi Rekat Farz',
                        style: const TextStyle(
                          color: Color(0xFFc8a84b),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ADIM ADIM KILAVUZ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1a5c38),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ...steps.map((step) => _StepCard(step: step, cardBg: cardBg, primaryText: primaryText, karanlik: karanlik)),
        ],
      ),
    );
  }
}

class _Step {
  final int no;
  final String ikon;
  final String baslik;
  final String aciklama;
  final String? arDua;
  final String? trOkunus;
  final String? meal;

  const _Step({
    required this.no,
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    this.arDua,
    this.trOkunus,
    this.meal,
  });
}

class _StepCard extends StatefulWidget {
  final _Step step;
  final Color cardBg;
  final Color primaryText;
  final bool karanlik;

  const _StepCard({
    required this.step,
    required this.cardBg,
    required this.primaryText,
    required this.karanlik,
  });

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(widget.step.ikon, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a5c38),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.step.no}',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.step.baslik,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: widget.primaryText,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF1a5c38),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFFE8F5EC)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.step.aciklama,
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.karanlik ? const Color(0xFFaaaaaa) : const Color(0xFF555555),
                      height: 1.6,
                    ),
                  ),
                  if (widget.step.arDua != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a5c38).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF1a5c38).withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.step.arDua!,
                            style: GoogleFonts.notoNaskhArabic(
                              fontSize: 18,
                              color: const Color(0xFF1a5c38),
                              height: 2.0,
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (widget.step.trOkunus != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFc8a84b).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.step.trOkunus!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8B6914),
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                  if (widget.step.meal != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.step.meal!,
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.karanlik ? const Color(0xFF888888) : const Color(0xFF666666),
                        height: 1.6,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
