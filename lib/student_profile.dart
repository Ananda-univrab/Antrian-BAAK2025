import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart'; // IMPORT ANIMASI
import 'login_screen.dart';
import 'main.dart'; // IMPORT TEMA

class StudentProfileScreen extends StatefulWidget {
  final String uid;
  StudentProfileScreen({required this.uid});

  @override
  _StudentProfileScreenState createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  
  final Color primaryBlue = Color(0xFF1565C0);
  
  Uint8List? _webImage; 
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserData();
  }

  void _loadUserData() async {
    if (widget.uid == 'demo123') {
      setState(() { _nameController.text = "Mahasiswa Demo"; });
      return;
    }

    try {
      var doc = await FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          var data = doc.data() as Map<String, dynamic>;
          _nameController.text = data['nama'] ?? "";
          _nimController.text = data['nim'] ?? "";
          if (data.containsKey('photo_url')) {
            _photoUrl = data['photo_url'];
          }
        });
      }
    } catch (e) { print("Error: $e"); }
  }

  // LOGIKA SIMPAN (SUPPORT DEMO & REAL)
  void _saveChanges() async {
    // 1. MODE DEMO
    if (widget.uid == 'demo123') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("Profil berhasil diperbarui! (Mode Demo)")));
      setState(() {});
      return;
    }

    // 2. MODE ASLI
    try {
      Map<String, dynamic> updateData = {};
      if (_nameController.text.isNotEmpty) updateData['nama'] = _nameController.text.trim();
      if (_nimController.text.isNotEmpty) updateData['nim'] = _nimController.text.trim();
      
      if (updateData.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(widget.uid).update(updateData);
      }

      String msg = "Profil berhasil diperbarui!";
      Color msgColor = Colors.green;

      if (_passController.text.isNotEmpty) {
        if (_passController.text.length >= 6) {
          try {
            await FirebaseAuth.instance.currentUser!.updatePassword(_passController.text.trim());
            msg = "Profil & Password berhasil disimpan! Login ulang.";
            _passController.clear();
          } catch (e) {
            msg = "Data disimpan, tapi Gagal ganti password (Login ulang dulu).";
            msgColor = Colors.orange;
          }
        } else {
          msg = "Password baru minimal 6 karakter.";
          msgColor = Colors.red;
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: msgColor, content: Text(msg)));
      setState(() {}); 
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Gagal: $e")));
    }
  }

  // LOGIKA FOTO (SUPPORT DEMO & REAL)
  void _pickAndUploadImage() async {
    final ImagePicker _picker = ImagePicker();
    XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      var f = await image.readAsBytes();
      setState(() { _webImage = f; });

      if (widget.uid == 'demo123') {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("Foto diperbarui! (Mode Demo)")));
         return;
      }

      try {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Mengupload foto...")));
        Reference ref = FirebaseStorage.instance.ref().child('profile_pics/${widget.uid}.jpg');
        await ref.putData(f, SettableMetadata(contentType: 'image/jpeg'));
        String downloadUrl = await ref.getDownloadURL();
        await FirebaseFirestore.instance.collection('users').doc(widget.uid).update({
          'photo_url': downloadUrl
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("Foto tersimpan permanen!")));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Gagal simpan: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        Color bgColor = isDark ? Color(0xFF121212) : Color(0xFFF5F7FA);
        Color cardColor = isDark ? Color(0xFF1E1E1E) : Colors.white;
        Color textColor = isDark ? Colors.white : Color(0xFF2D3436);
        Color inputFillColor = isDark ? Colors.black12 : Colors.grey[100]!;
        Color hintColor = isDark ? Colors.grey[400]! : Colors.grey;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: isDark ? Colors.black : primaryBlue,
            title: Text("Akun Mahasiswa", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
            iconTheme: IconThemeData(color: Colors.white),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: "Profil Saya", icon: Icon(Icons.person_outline)),
                Tab(text: "Riwayat", icon: Icon(Icons.history)),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildProfileTab(isDark, cardColor, textColor, inputFillColor, hintColor),
              _buildHistoryTab(isDark, cardColor, textColor, hintColor),
            ],
          ),
        );
      }
    );
  }

  // --- TAB 1: PROFIL (DENGAN ANIMASI) ---
  Widget _buildProfileTab(bool isDark, Color cardColor, Color textColor, Color inputFill, Color hintColor) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          // ANIMASI 1: KARTU ID MUNCUL MEMBESAR (ZOOM IN)
          ZoomIn( // <--- PASTIKAN ADA INI
            duration: Duration(milliseconds: 800), // Durasi animasi
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark ? [Colors.black87, Colors.grey[900]!] : [Color(0xFF1565C0), Color(0xFF0D47A1)], 
                  begin: Alignment.topLeft, end: Alignment.bottomRight
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8))]
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("MAHASISWA", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                        SizedBox(height: 5),
                        Text(_nameController.text.isEmpty ? "Mahasiswa" : _nameController.text, 
                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          maxLines: 1, overflow: TextOverflow.ellipsis
                        ),
                        Text("Universitas Abdurrab", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  // TOMBOL TEMA
                  InkWell(
                    onTap: () {
                      themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
                    },
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white24, 
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white30)
                      ),
                      child: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
          ),

          SizedBox(height: 25),

          // ANIMASI 2: FORM MUNCUL DARI BAWAH (FADE IN UP)
          FadeInUp( // <--- PASTIKAN ADA INI
            delay: Duration(milliseconds: 300),
            child: Container(
              padding: EdgeInsets.all(25),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pengaturan Akun", style: TextStyle(color: hintColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  SizedBox(height: 20),
                  
                  _buildTextField("Nama Lengkap", Icons.badge_outlined, _nameController, false, textColor, inputFill, hintColor),
                  SizedBox(height: 20),

                  // NIM BISA DIEDIT
                  _buildTextField("NIM", Icons.numbers, _nimController, false, textColor, inputFill, hintColor), 
                  SizedBox(height: 20),

                  _buildTextField("Password Baru (Opsional)", Icons.lock_outline, _passController, true, textColor, inputFill, hintColor),
                  
                  SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 5
                      ),
                      onPressed: _saveChanges,
                      child: Text("SIMPAN PERUBAHAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 30),
          
          // ANIMASI 3: TOMBOL KELUAR
          FadeInUp(
            delay: Duration(milliseconds: 500),
            child: Center(
              child: TextButton.icon(
                icon: Icon(Icons.logout, color: Colors.red),
                label: Text("Keluar Aplikasi", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                onPressed: () async {
                   await FirebaseAuth.instance.signOut();
                   Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginScreen()));
                },
              ),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
  
  // --- TAB 2: RIWAYAT (ANIMATED LIST) ---
  Widget _buildHistoryTab(bool isDark, Color cardColor, Color textColor, Color subTextColor) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATISTIK TOTAL (SLIDE DARI ATAS)
          FadeInDown(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('antrian').where('uid_mahasiswa', isEqualTo: widget.uid).snapshots(),
              builder: (context, snapshot) {
                String count = snapshot.hasData ? snapshot.data!.docs.length.toString() : "0";
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    children: [
                      Text(count, style: GoogleFonts.bebasNeue(fontSize: 48, color: Colors.white)),
                      Text("Total Layanan Diambil", style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                );
              }
            ),
          ),

          SizedBox(height: 25),
          FadeInLeft(child: Text("Riwayat Aktivitas", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: textColor))),
          SizedBox(height: 10),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('antrian').where('uid_mahasiswa', isEqualTo: widget.uid).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                var docs = snapshot.data!.docs;
                if (docs.isEmpty) return Center(child: Text("Belum ada riwayat.", style: TextStyle(color: textColor)));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index];
                    bool isDone = data['status'] == 'completed';
                    String jamDaftar = "-";
                    String durasi = "-";
                    
                    if (data['waktu_daftar'] != null) {
                      DateTime dt = (data['waktu_daftar'] as Timestamp).toDate();
                      jamDaftar = "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
                      DateTime end = DateTime.now();
                      if (isDone && (data.data() as Map).containsKey('waktu_selesai') && data['waktu_selesai'] != null) {
                         end = (data['waktu_selesai'] as Timestamp).toDate();
                      }
                      Duration diff = end.difference(dt);
                      if (diff.inMinutes < 60) durasi = "${diff.inMinutes} mnt";
                      else durasi = "${diff.inHours} jam";
                      
                      if (isDone) durasi = "Selesai dlm $durasi";
                      else durasi = "Menunggu $durasi";
                    }

                    // LIST ITEM (ANIMASI SATU PER SATU DARI KIRI)
                    return FadeInLeft(
                      delay: Duration(milliseconds: index * 100),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 12),
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDone ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10)
                              ),
                              child: Icon(isDone ? Icons.check_circle : Icons.hourglass_top, color: isDone ? Colors.green : Colors.blue),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(data['layanan'], style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                                  Text("No. ${data['nomor_antrian']} • Jam $jamDaftar", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(durasi),
                              backgroundColor: isDone ? Colors.green : Colors.orange,
                              labelStyle: TextStyle(color: Colors.white, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller, bool isPass, Color textColor, Color fillColor, Color hintColor) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: hintColor),
        prefixIcon: Icon(icon, color: primaryBlue),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
    );
  }
}