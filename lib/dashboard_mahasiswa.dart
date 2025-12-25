import 'dart:async'; // Tambahan untuk StreamSubscription
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:audioplayers/audioplayers.dart'; // PENTING: Audio
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'student_profile.dart';
import 'main.dart';

class DashboardMahasiswa extends StatefulWidget {
  final String uid;
  DashboardMahasiswa({required this.uid});

  @override
  _DashboardMahasiswaState createState() => _DashboardMahasiswaState();
}

class _DashboardMahasiswaState extends State<DashboardMahasiswa> {
  StreamSubscription? _antrianSubscription;
  bool _isNotified = false; // Agar notifikasi tidak muncul berkali-kali

  @override
  void initState() {
    super.initState();
    _listenToQueueUpdates();
  }

  @override
  void dispose() {
    _antrianSubscription?.cancel(); // Matikan pendengar saat keluar
    super.dispose();
  }

  // --- FUNGSI MATA-MATA (LISTENER) ---
  // Fungsi ini akan 'memantau' database diam-diam.
  // Kalau status berubah jadi 'serving', dia akan teriak (bunyi).
  void _listenToQueueUpdates() {
    _antrianSubscription = FirebaseFirestore.instance
        .collection('antrian')
        .where('uid_mahasiswa', isEqualTo: widget.uid)
        .where('status', isEqualTo: 'serving') // Pantau yang statusnya serving
        .snapshots()
        .listen((snapshot) {
      
      if (snapshot.docs.isNotEmpty) {
        // Jika ada antrian yang dipanggil dan belum dinotifikasi
        if (!_isNotified) {
          var data = snapshot.docs.first;
          _playNotificationSound(); // BUNYIKAN SUARA
          _showPanggilanDialog(data['dilayani_di'] ?? "Loket"); // TAMPILKAN POPUP
          
          setState(() {
            _isNotified = true; // Tandai sudah bunyi biar ga looping
          });
        }
      } else {
        // Reset jika tidak ada antrian serving (misal sudah selesai)
        if (_isNotified) {
          setState(() {
            _isNotified = false; 
          });
        }
      }
    });
  }

  // 1. MAINKAN SUARA
  void _playNotificationSound() async {
    final player = AudioPlayer();
    // Menggunakan suara notifikasi 'ting-nong' standar web
    await player.play(UrlSource('https://actions.google.com/sounds/v1/alarms/bugle_tune.ogg'));
  }

  // 2. TAMPILKAN POP-UP
  void _showPanggilanDialog(String loket) {
    showDialog(
      context: context,
      barrierDismissible: false, // Tidak bisa ditutup sembarangan
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Column(
            children: [
              Icon(Icons.notifications_active, size: 50, color: Colors.orange),
              SizedBox(height: 10),
              Text("GILIRAN ANDA!", style: GoogleFonts.bebasNeue(fontSize: 32, color: Colors.black)),
            ],
          ),
          content: Text(
            "Silakan segera menuju $loket sekarang juga.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                onPressed: () {
                  Navigator.of(context).pop(); // Tutup dialog
                  // _isNotified tetap true agar tidak bunyi lagi
                },
                child: Text("BAIK, SAYA MENUJU KESANA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        Color bgColor = isDark ? Color(0xFF121212) : Color(0xFFF8F9FD);
        Color cardColor = isDark ? Color(0xFF1E1E1E) : Colors.white;
        Color textColor = isDark ? Colors.white : Colors.black87;
        Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;

        return Scaffold(
          backgroundColor: bgColor,
          body: Stack(
            children: [
              // BACKGROUND HEADER
              FadeInDown(
                duration: Duration(milliseconds: 800),
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark 
                          ? [Colors.black, Color(0xFF1565C0)] 
                          : [Color(0xFF2962FF), Color(0xFF448AFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30)
                    )
                  ),
                ),
              ),
              
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      
                      // HEADER PROFILE
                      FadeInLeft(
                        delay: Duration(milliseconds: 300),
                        child: StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance.collection('users').doc(widget.uid).snapshots(),
                          builder: (context, snapshot) {
                            String displayName = "Mahasiswa";
                            if(snapshot.hasData && snapshot.data!.exists) {
                              var data = snapshot.data!.data() as Map<String, dynamic>?;
                              displayName = (data != null && data.containsKey('nama')) ? data['nama'] : "Mahasiswa";
                            }

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Selamat Datang,", style: TextStyle(color: Colors.white70, fontSize: 16)),
                                      Text(
                                        displayName,
                                        style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => StudentProfileScreen(uid: widget.uid)));
                                  },
                                  child: CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.white24,
                                    child: Icon(Icons.person, color: Colors.white),
                                  ),
                                )
                              ],
                            );
                          }
                        ),
                      ),

                      SizedBox(height: 30),

                      // TIKET ANTRIAN
                      FadeInUp(
                        delay: Duration(milliseconds: 500),
                        child: Text("Tiket Antrian", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                      ),
                      SizedBox(height: 10),
                      
                      ZoomIn(
                        delay: Duration(milliseconds: 600),
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('antrian')
                              .where('uid_mahasiswa', isEqualTo: widget.uid)
                              .where('status', whereIn: ['waiting', 'serving'])
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                              return _buildPromoCard(cardColor, textColor, isDark ? Colors.grey : Colors.black54); 
                            }
                            var data = snapshot.data!.docs.first;
                            return _buildTicketCard(data, cardColor);
                          },
                        ),
                      ),

                      SizedBox(height: 30),

                      // MENU LAYANAN
                      FadeInUp(
                        delay: Duration(milliseconds: 800),
                        child: Text("Layanan BAAK", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: textColor))
                      ),
                      SizedBox(height: 15),
                      
                      GridView.count(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        children: [
                          FadeInUp(delay: Duration(milliseconds: 900), child: _buildMenuCard(context, "Akademik", FontAwesomeIcons.bookOpen, Colors.blue, "KRS", "Loket 1", cardColor, textColor)),
                          FadeInUp(delay: Duration(milliseconds: 1000), child: _buildMenuCard(context, "Keuangan", FontAwesomeIcons.coins, Colors.orange, "KEU", "Loket 2", cardColor, textColor)),
                          FadeInUp(delay: Duration(milliseconds: 1100), child: _buildMenuCard(context, "Surat Ket.", FontAwesomeIcons.fileSignature, Colors.purple, "SK", "Loket 1", cardColor, textColor)),
                          FadeInUp(delay: Duration(milliseconds: 1200), child: _buildMenuCard(context, "Ijazah", FontAwesomeIcons.graduationCap, Colors.teal, "IJZ", "Loket 2", cardColor, textColor)),
                        ],
                      ),
                      
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTicketCard(DocumentSnapshot data, Color cardColor) {
    bool isServing = data['status'] == 'serving';
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isServing ? Color(0xFF43A047) : cardColor, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 5))]
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isServing ? "GILIRAN ANDA!" : "ANTRIAN ANDA", 
                style: TextStyle(color: isServing ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: isServing ? Colors.white24 : Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                child: Text(data['layanan'], style: TextStyle(color: isServing ? Colors.white : Colors.blue, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          Divider(height: 30, color: isServing ? Colors.white24 : Colors.grey[200]),
          Text(data['nomor_antrian'], 
            style: GoogleFonts.bebasNeue(fontSize: 64, color: isServing ? Colors.white : Color(0xFF2962FF), letterSpacing: 5)),
          SizedBox(height: 10),
          if(isServing)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
              child: Text("KE ${data['dilayani_di']}", style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold)),
            )
          else
            Text("Mohon menunggu panggilan...", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPromoCard(Color cardColor, Color textColor, Color subColor) {
    return Container(
      padding: EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))]
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Antrian Kosong", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                SizedBox(height: 5),
                Text("Silakan pilih layanan di bawah untuk mengambil nomor antrian baru.", style: TextStyle(color: subColor, fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.confirmation_number_outlined, size: 50, color: Colors.blue[200]),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, String kode, String loket, Color cardColor, Color textColor) {
    return InkWell(
      onTap: () => _ambilAntrian(context, kode, loket),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5))]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 15),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
          ],
        ),
      ),
    );
  }

  void _ambilAntrian(BuildContext context, String layanan, String loket) async {
    // 1. Cek apakah sudah ada antrian
    var cekAntrian = await FirebaseFirestore.instance
        .collection('antrian')
        .where('uid_mahasiswa', isEqualTo: widget.uid)
        .where('status', isEqualTo: 'waiting')
        .get();

    if (cekAntrian.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Anda masih memiliki antrian aktif!")));
      return;
    }

    String namaMhs = "Mahasiswa";
    String nimMhs = "-";
    try {
      var userDoc = await FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
      if(userDoc.exists) {
        var data = userDoc.data() as Map<String, dynamic>;
        namaMhs = data['nama'] ?? "Mahasiswa";
        nimMhs = data['nim'] ?? "-";
      }
    } catch (e) {}

    String noAntrian = "$layanan-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}";

    await FirebaseFirestore.instance.collection('antrian').add({
      'uid_mahasiswa': widget.uid,
      'nama_mhs': namaMhs,
      'nim_mhs': nimMhs,
      'nomor_antrian': noAntrian,
      'layanan': layanan,
      'target_loket': loket,
      'status': 'waiting', 
      'waktu_daftar': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Color(0xFF2962FF), content: Text("Berhasil mengambil antrian!")));
  }
}