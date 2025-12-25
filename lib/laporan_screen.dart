import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart'; // <<< IMPORT ANIMASI DITAMBAHKAN
import 'main.dart'; // Untuk Theme

class LaporanAktivitasScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        
        Color bgColor = isDark ? Color(0xFF121212) : Color(0xFFF5F6FA);
        Color cardColor = isDark ? Color(0xFF1E1E1E) : Colors.white;
        Color textColor = isDark ? Colors.white : Colors.black87;
        Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
        Color appBarColor = isDark ? Colors.black : Color(0xFF1565C0);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: FadeInDown(child: Text("Laporan Aktivitas User", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white))),
            backgroundColor: appBarColor,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(child: Text("Statistik Penggunaan", 
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.blue[200] : Color(0xFF0D47A1)))),
                FadeInLeft(delay: Duration(milliseconds: 100), child: Text("Total layanan yang diselesaikan per mahasiswa", style: TextStyle(color: subTextColor))),
                SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('role', isEqualTo: 'mahasiswa')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                      var docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        return Center(child: Text("Belum ada data", style: TextStyle(color: textColor)));
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index].data() as Map<String, dynamic>;
                          String uid = docs[index].id;
                          String nama = data['nama'] ?? "Tanpa Nama";
                          String nim = data['nim'] ?? "-";

                          // LIST ITEM DENGAN ANIMASI FADE IN UP STAGGERED
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 50),
                            child: Card(
                              margin: EdgeInsets.only(bottom: 12), 
                              elevation: 0,
                              color: cardColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.withOpacity(0.2))
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: isDark ? Colors.blue.withOpacity(0.2) : Colors.blue[50],
                                      child: Text(nama.isNotEmpty ? nama[0].toUpperCase() : "?", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.blue[200] : Colors.blue)),
                                    ),
                                    SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(nama, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                                          Text(nim, style: TextStyle(color: subTextColor, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    _buildUsageCount(uid, isDark),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildUsageCount(String uid, bool isDark) {
    return FutureBuilder<AggregateQuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('antrian')
          .where('uid_mahasiswa', isEqualTo: uid)
          .where('status', isEqualTo: 'completed')
          .count()
          .get(),
      builder: (context, snapshot) {
        String count = "...";
        if (snapshot.hasData) count = snapshot.data!.count.toString();
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? Colors.green.withOpacity(0.1) : Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.withOpacity(0.3))
          ),
          child: Column(
            children: [
              Text(count, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green[800])),
              Text("Layanan", style: TextStyle(fontSize: 10, color: Colors.green[800])),
            ],
          ),
        );
      },
    );
  }
}