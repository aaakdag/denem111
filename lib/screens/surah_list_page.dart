import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_data.dart';
import '../services/app_state.dart';
import 'surah_detail_page.dart';

class SurahListPage extends StatefulWidget {
  const SurahListPage({super.key});

  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  final TextEditingController _ara = TextEditingController();
  List<Map<String, dynamic>> _liste = [];

  @override
  void initState() {
    super.initState();
    _liste = QuranData.sureler;
  }

  void _filtrele(String q) {
    setState(() {
      _liste = QuranData.sureler
          .where((s) =>
              s['tr'].toString().toLowerCase().contains(q.toLowerCase()) ||
              s['no'].toString().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final karanlik = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title:
            const Text('Kuran-i Kerim', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _ara,
              onChanged: _filtrele,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Sure ara...',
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
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _liste.length,
        itemBuilder: (context, i) {
          final sure = _liste[i];
          final sureNo = sure['no'] as int;
          final hasBookmark = state.suredeYerImiVarMi(sureNo);
          final bookmarkAyet = state.sureIlkYerImiAyeti(sureNo);
          final isSonOkunan = state.sonOkunanSureNo == sureNo;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isSonOkunan
                  ? (karanlik
                      ? const Color(0xFF0d2b1a)
                      : const Color(0xFFf0faf4))
                  : (karanlik ? const Color(0xFF1a1a2e) : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: isSonOkunan
                  ? Border.all(
                      color: const Color(0xFF1a5c38).withOpacity(0.5), width: 1)
                  : null,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2))
              ],
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1a5c38), Color(0xFF2e9e55)]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                    child: Text('${sure['no']}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13))),
              ),
              title: Row(
                children: [
                  Text(sure['tr'],
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: karanlik
                              ? Colors.white
                              : const Color(0xFF1a2e1e))),
                  if (isSonOkunan) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a5c38).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('son okunan',
                          style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF1a5c38),
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
              subtitle: Text('${sure['ayet']} ayet  -  ${sure['yer']}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasBookmark)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(Icons.bookmark,
                          size: 16, color: Color(0xFFc8a84b)),
                    ),
                  Text(sure['ar'],
                      style: const TextStyle(
                          fontSize: 20,
                          color: Color(0xFF1a5c38),
                          fontFamily: 'serif'),
                      textDirection: TextDirection.rtl),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SurahDetailPage(
                    sure: sure,
                    scrollToAyetNo: bookmarkAyet,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
