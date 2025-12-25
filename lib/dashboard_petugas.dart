import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:animate_do/animate_do.dart';

import 'login_screen.dart';
import 'riwayat_screen.dart';
import 'laporan_screen.dart'; 
import 'settings_screen.dart';
import 'manajemen_user.dart'; // Import Halaman Manajemen User
import 'main.dart';

class DashboardPetugas extends StatelessWidget {
  final Color primaryColor = Color(0xFF1565C0);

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
        Color appBarColor = isDark ? Colors.black : primaryColor;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: Text("Admin Antrian Pelayanan BAAK", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
            backgroundColor: appBarColor,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            actions: [
              Container(
                margin: EdgeInsets.only(right: 10),
                child: IconButton(
                  tooltip: "Logout",
                  icon: Icon(Icons.power_settings_new, color: Colors.white, size: 26), 
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginScreen()));
                  },
                ),
              )
            ],
          ),
          drawer: _buildDrawer(context, isDark, cardColor, textColor),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInDown(child: Text("Ringkasan Hari Ini", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: textColor))),
                  SizedBox(height: 15),
                  
                  ZoomIn(child: _buildStatistikRow1(cardColor, textColor)),
                  SizedBox(height: 15),

                  // USER TERDAFTAR (KLIK MEMBUKA MANAJEMEN USER)
                  ZoomIn(delay: Duration(milliseconds: 200), child: _buildStatistikRow2(context, cardColor, textColor)),
                  
                  SizedBox(height: 30),
                  
                  FadeInLeft(child: Text("Kontrol Loket", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: textColor))),
                  SizedBox(height: 15),
                  
                  Row(
                    children: [
                      Expanded(child: FadeInLeft(delay: Duration(milliseconds: 200), child: _buildLoketCard("Loket 1", "Administrasi", Colors.blueAccent, cardColor, textColor, subTextColor))),
                      SizedBox(width: 15),
                      Expanded(child: FadeInRight(delay: Duration(milliseconds: 200), child: _buildLoketCard("Loket 2", "Administrasi", Colors.orange, cardColor, textColor, subTextColor))),
                    ],
                  ),

                  SizedBox(height: 30),

                  FadeInUp(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Antrian Menunggu", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                        Chip(
                          label: Text("Live Update"), 
                          backgroundColor: isDark ? Colors.blue.withOpacity(0.2) : Colors.blue[50], 
                          labelStyle: TextStyle(color: isDark ? Colors.blue[200] : primaryColor, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('antrian')
                        .where('status', isEqualTo: 'waiting')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                      var docs = snapshot.data!.docs;

                      if (docs.isEmpty) return _buildEmptyState(subTextColor);

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index];
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 100),
                            child: _buildAntrianItem(data, index, cardColor, textColor, subTextColor)
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }
    );
  }

  // --- WIDGET PENDUKUNG ---

  Widget _buildStatistikRow1(Color cardColor, Color textColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('antrian').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return LinearProgressIndicator();
        var allDocs = snapshot.data!.docs;
        var total = allDocs.length;
        var waiting = allDocs.where((d) => d['status'] == 'waiting').length;
        var served = allDocs.where((d) => d['status'] == 'completed').length;

        return Row(
          children: [
            _buildStatCard("Total Report Layanan", total.toString(), Colors.indigo, FontAwesomeIcons.listOl, cardColor, textColor, null),
            SizedBox(width: 10),
            _buildStatCard("Menunggu", waiting.toString(), Colors.redAccent, FontAwesomeIcons.hourglassHalf, cardColor, textColor, null),
            SizedBox(width: 10),
            _buildStatCard("Layanan Selesai", served.toString(), Colors.teal, FontAwesomeIcons.checkCircle, cardColor, textColor, null),
          ],
        );
      }
    );
  }

  Widget _buildStatistikRow2(BuildContext context, Color cardColor, Color textColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'mahasiswa')
          .snapshots(),
      builder: (context, snapshot) {
        String count = "...";
        if (snapshot.hasData) {
          count = snapshot.data!.docs.length.toString();
        }
        
       return InkWell(
          onTap: () {
            // Arahkan ke ManajemenUserScreen (Edit/Hapus/Password)
            Navigator.push(context, MaterialPageRoute(builder: (context) => ManajemenUserScreen()));
          },
          // ... (sisanya sama)
          child: Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.blue[800], 
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 4))]
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(FontAwesomeIcons.users, color: Colors.white, size: 24),
                    SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(count, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text("Akun Mahasiswa Terdaftar", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16)
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildStatCard(String title, String value, Color iconColor, IconData icon, Color cardColor, Color textColor, VoidCallback? onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Card(
          elevation: 0,
          color: cardColor, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.withOpacity(0.2))),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
            child: Column(
              children: [
                Icon(icon, color: iconColor, size: 24),
                SizedBox(height: 8),
                Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: iconColor)),
                Text(title, style: TextStyle(color: Colors.grey, fontSize: 10), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoketCard(String namaLoket, String deskripsi, Color color, Color cardColor, Color textColor, Color subTextColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('antrian')
          .where('status', isEqualTo: 'serving')
          .where('dilayani_di', isEqualTo: namaLoket)
          .snapshots(),
      builder: (context, snapshot) {
        bool isBusy = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
        DocumentSnapshot? activeData = isBusy ? snapshot.data!.docs.first : null;

        return Container(
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, spreadRadius: 1)],
            border: Border(left: BorderSide(color: isBusy ? Colors.redAccent : color, width: 4))
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(namaLoket, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                      Text(deskripsi, style: TextStyle(color: subTextColor, fontSize: 12)),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isBusy ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6)
                    ),
                    child: Text(isBusy ? "Sibuk" : "Ready", 
                      style: TextStyle(color: isBusy ? Colors.red : Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              
              SizedBox(height: 15),

              if (isBusy) ...[
                Center(
                  child: Column(
                    children: [
                      Text("Sedang Melayani:", style: TextStyle(color: subTextColor, fontSize: 12)),
                      Text(activeData!['nomor_antrian'], style: GoogleFonts.bebasNeue(fontSize: 36, color: textColor)),
                      Text(
                        (activeData.data() as Map).containsKey('nama_mhs') ? activeData['nama_mhs'] : "Mahasiswa",
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                        maxLines: 1, overflow: TextOverflow.ellipsis
                      )
                    ],
                  ),
                ),
                SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.check, size: 16),
                    label: Text("SELESAIKAN"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0
                    ),
                    onPressed: () async {
                      await FirebaseFirestore.instance.collection('antrian').doc(activeData.id).update({
                        'status': 'completed',
                        'waktu_selesai': FieldValue.serverTimestamp(),
                      });
                    },
                  ),
                )
              ] else ...[
                Text("Menunggu...", style: TextStyle(fontStyle: FontStyle.italic, color: subTextColor, fontSize: 12)),
                SizedBox(height: 34),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.mic, size: 16),
                    label: Text("PANGGIL"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0
                    ),
                    onPressed: () {
                      _panggilAntrian(namaLoket);
                    },
                  ),
                )
              ]
            ],
          ),
        );
      }
    );
  }

  Widget _buildAntrianItem(DocumentSnapshot data, int index, Color cardColor, Color textColor, Color subTextColor) {
    var map = data.data() as Map<String, dynamic>;
    String namaMhs = map['nama_mhs'] ?? "Mahasiswa";
    String nimMhs = map['nim_mhs'] ?? "-";
    String layanan = map['layanan'] ?? "-";
    
    String jamDaftar = "-";
    if (map['waktu_daftar'] != null) {
       DateTime dt = (map['waktu_daftar'] as Timestamp).toDate();
       jamDaftar = "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
    }

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.withOpacity(0.2))),
      child: Padding(
        padding: const EdgeInsets.all(10.0), // Padding yang benar
        child: Row(
          children: [
            // Nomor Urut (Bulat Biru)
            Container(
              width: 45, height: 45,
              decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text((index + 1).toString(), style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18))),
            ),
            SizedBox(width: 15),
            
            // Detail Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nomor Antrian Besar
                  Text(map['nomor_antrian'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                  
                  // Nama & NIM
                  Row(
                    children: [
                      Icon(Icons.person, size: 14, color: subTextColor),
                      SizedBox(width: 4),
                      Flexible(child: Text("$namaMhs ($nimMhs)", style: TextStyle(fontWeight: FontWeight.w600, color: textColor), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  
                  // Layanan & Jam
                  SizedBox(height: 4), 
                  Row(
                    children: [
                      Icon(Icons.layers, size: 12, color: subTextColor), 
                      Text(" $layanan  •  ", style: TextStyle(color: subTextColor, fontSize: 12)), 
                      Icon(Icons.access_time, size: 12, color: subTextColor), 
                      Text(" Jam $jamDaftar", style: TextStyle(color: subTextColor, fontSize: 12))
                    ]
                  )
                ],
              ),
            ),
            
            // Panah
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.mugHot, size: 50, color: Colors.grey[300]),
          SizedBox(height: 10),
          Text("Tidak ada antrian", style: TextStyle(color: textColor)),
        ],
      ),
    );
  }
  
  Widget _buildDrawer(BuildContext context, bool isDark, Color cardColor, Color textColor) {
     return Drawer(
       backgroundColor: cardColor,
       child: ListView(
         padding: EdgeInsets.zero,
         children: [
           UserAccountsDrawerHeader(
             decoration: BoxDecoration(
               color: isDark ? Colors.black : Color(0xFF1565C0),
               image: DecorationImage(
                 image: NetworkImage("https://www.transparenttextures.com/patterns/cubes.png"),
                 fit: BoxFit.cover,
                 colorFilter: ColorFilter.mode(Color(0xFF1565C0).withOpacity(0.6), BlendMode.dstATop)
               )
             ),
             accountName: Text("Admin Petugas", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
             accountEmail: Text("admin@baak.com", style: TextStyle(color: Colors.white70)),
             currentAccountPicture: CircleAvatar(
               backgroundColor: Colors.white, 
               child: Icon(Icons.admin_panel_settings, color: Color(0xFF1565C0), size: 35)
             ),
           ),
           ListTile(
             leading: Icon(Icons.dashboard_rounded, color: Color(0xFF1565C0)), 
             title: Text("Dashboard", style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)), 
             onTap: (){ Navigator.pop(context); }
           ),
           ListTile(
             leading: Icon(Icons.history_rounded, color: textColor), 
             title: Text("Riwayat Layanan", style: TextStyle(color: textColor)), 
             onTap: (){
               Navigator.pop(context); 
               Navigator.push(context, MaterialPageRoute(builder: (context) => RiwayatLayananScreen()));
             }
           ),
           ListTile(
             leading: Icon(Icons.analytics_outlined, color: textColor), 
             title: Text("Laporan Aktivitas", style: TextStyle(color: textColor)), 
             onTap: (){
               Navigator.pop(context); 
               // Arahkan ke LaporanAktivitasScreen (Statistik)
               Navigator.push(context, MaterialPageRoute(builder: (context) => LaporanAktivitasScreen()));
             }
           ),
           Divider(color: Colors.grey.withOpacity(0.2)),
           ListTile(
             leading: Icon(Icons.settings_rounded, color: textColor), 
             title: Text("Pengaturan", style: TextStyle(color: textColor)), 
             onTap: (){
               Navigator.pop(context); 
               Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsScreen()));
             }
           ),
         ],
       ),
     );
  }
  void _panggilAntrian(String loket) async {
    var snapshot = await FirebaseFirestore.instance
        .collection('antrian')
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      var docId = snapshot.docs.first.id;
      await FirebaseFirestore.instance.collection('antrian').doc(docId).update({
        'status': 'serving',
        'dilayani_di': loket,
        'waktu_panggil': FieldValue.serverTimestamp()
      });
      
      final player = AudioPlayer();
      await player.play(UrlSource('https://actions.google.com/sounds/v1/alarms/beep_short.ogg'));
    }
  }
}