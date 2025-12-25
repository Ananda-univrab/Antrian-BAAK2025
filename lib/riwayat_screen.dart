import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; 
import 'package:animate_do/animate_do.dart'; // WAJIB DIIMPORT UNTUK ANIMASI
import 'main.dart'; // Untuk Theme

class RiwayatLayananScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        
        Color bgColor = isDark ? Color(0xFF121212) : Color(0xFFF5F6FA);
        Color cardColor = isDark ? Color(0xFF1E1E1E) : Colors.white;
        Color textColor = isDark ? Colors.white : Color(0xFF2C3E50);
        Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
        Color primaryColor = Color(0xFF1565C0);
        Color appBarColor = isDark ? Colors.black : primaryColor;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: FadeInDown(child: Text("Riwayat Pelayanan", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white))),
            backgroundColor: appBarColor,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(child: Text("Laporan Kinerja", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.blue[200] : Color(0xFF0D47A1)))),
                FadeInLeft(delay: Duration(milliseconds: 200), child: Text("Data mahasiswa dan durasi pelayanan", style: TextStyle(color: subTextColor))),
                SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('antrian')
                        .where('status', isEqualTo: 'completed') 
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                      var docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        return Center(child: Text("Belum ada data riwayat", style: TextStyle(color: textColor)));
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index].data() as Map<String, dynamic>;
                          
                          String nama = data['nama_mhs'] ?? "Mahasiswa (Data Lama)";
                          String nim = data['nim_mhs'] ?? "-";
                          String noAntrian = data['nomor_antrian'] ?? "?";
                          String layanan = data['layanan'] ?? "-";
                          String loket = data['dilayani_di'] ?? "-";

                          // Hitung Durasi (Logika yang sama)
                          String durasiTeks = "-";
                          if (data['waktu_panggil'] != null && data['waktu_selesai'] != null) {
                            Timestamp start = data['waktu_panggil'];
                            Timestamp end = data['waktu_selesai'];
                            Duration diff = end.toDate().difference(start.toDate());
                            durasiTeks = "${diff.inMinutes}m ${diff.inSeconds % 60}d";
                            if (diff.inSeconds < 1) durasiTeks = "< 1s";
                          }

                          // LIST ITEM DENGAN ANIMASI STAGGERED
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 100),
                            child: Card(
                              margin: EdgeInsets.only(bottom: 15),
                              elevation: 2,
                              color: cardColor,
                              shadowColor: Colors.grey.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: BorderSide(color: Colors.grey.withOpacity(0.2))
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Kolom Nomor Antrian
                                        Container(
                                          padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                                          decoration: BoxDecoration(
                                            color: isDark ? Colors.blue.withOpacity(0.2) : Color(0xFFE3F2FD), 
                                            borderRadius: BorderRadius.circular(12)
                                          ),
                                          child: Column(
                                            children: [
                                              Text("No. Antrian", style: TextStyle(fontSize: 10, color: isDark ? Colors.blue[200] : Colors.blue[800])),
                                              Text(noAntrian, style: GoogleFonts.bebasNeue(fontSize: 28, color: isDark ? Colors.white : Color(0xFF1565C0))),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 15),
                                        
                                        // Kolom Detail Mahasiswa
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(nama, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                                              SizedBox(height: 4),
                                              Row(children: [Icon(Icons.badge_outlined, size: 14, color: subTextColor), SizedBox(width: 5), Text("NIM: $nim", style: TextStyle(color: subTextColor, fontWeight: FontWeight.w500))]),
                                              SizedBox(height: 4),
                                              Row(children: [Icon(Icons.layers_outlined, size: 14, color: subTextColor), SizedBox(width: 5), Text("$layanan - $loket", style: TextStyle(color: subTextColor, fontSize: 12))]),
                                            ],
                                          ),
                                        ),
                                        
                                        Icon(Icons.check_circle, color: Colors.green, size: 28),
                                      ],
                                    ),
                                    
                                    SizedBox(height: 15),
                                    Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                                    SizedBox(height: 10),

                                    // Bagian Durasi
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("Lama Pelayanan:", style: TextStyle(color: subTextColor, fontSize: 12)),
                                        Row(
                                          children: [
                                            Icon(Icons.timer_outlined, size: 16, color: Colors.orange[800]),
                                            SizedBox(width: 5),
                                            Text(durasiTeks, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[900])),
                                          ],
                                        )
                                      ],
                                    )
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
}