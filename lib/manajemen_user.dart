import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; 
import 'package:animate_do/animate_do.dart'; // <<< IMPORT ANIMASI DITAMBAHKAN
import 'main.dart'; // Untuk Theme

class ManajemenUserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        Color bgColor = isDark ? Color(0xFF121212) : Color(0xFFF5F6FA);
        Color textColor = isDark ? Colors.white : Colors.black87;
        Color cardColor = isDark ? Color(0xFF1E1E1E) : Colors.white;
        Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
        Color appBarColor = isDark ? Colors.black : Color(0xFF1565C0);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: FadeInDown(child: Text("Data Mahasiswa", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white))),
            backgroundColor: appBarColor,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(child: Text("Master Data User", 
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.blue[200] : Color(0xFF0D47A1)))),
                FadeInLeft(delay: Duration(milliseconds: 100), child: Text("Kelola data akun mahasiswa & password", style: TextStyle(color: subTextColor))),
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

                      if (docs.isEmpty) return Center(child: Text("Belum ada data", style: TextStyle(color: textColor)));

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index].data() as Map<String, dynamic>;
                          String uid = docs[index].id;
                          String nama = data['nama'] ?? "-";
                          String nim = data['nim'] ?? "-";
                          String email = data['email'] ?? "-";
                          String pass = data['password'] ?? "Tidak tersimpan";
                          
                          // LIST ITEM DENGAN ANIMASI FADE IN UP STAGGERED
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 70), // Efek berurutan
                            child: Card(
                              margin: EdgeInsets.only(bottom: 12),
                              elevation: 0,
                              color: cardColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.withOpacity(0.2))),
                              child: ExpansionTile(
                                leading: CircleAvatar(
                                  backgroundColor: isDark ? Colors.blue.withOpacity(0.2) : Colors.blue[50],
                                  child: Text(nama.isNotEmpty ? nama[0].toUpperCase() : "?", style: TextStyle(color: isDark ? Colors.blue[200] : Colors.blue, fontWeight: FontWeight.bold)),
                                ),
                                title: Text(nama, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("NIM: $nim", style: TextStyle(color: subTextColor)),
                                  ],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Divider(color: Colors.grey.withOpacity(0.2)),
                                        _buildInfoRow("Email", email, Icons.email, subTextColor, textColor),
                                        SizedBox(height: 10),
                                        _buildInfoRow("Password", pass, Icons.vpn_key, subTextColor, Colors.redAccent),
                                        SizedBox(height: 15),
                                        _buildInfoRow("Waktu Aktif", "Tidak dicatat", Icons.history, subTextColor, Colors.orange), 
                                        SizedBox(height: 15),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            TextButton.icon(
                                              icon: Icon(Icons.delete, color: Colors.red),
                                              label: Text("Hapus Akun", style: TextStyle(color: Colors.red)),
                                              onPressed: () => _deleteUser(context, uid),
                                            ),
                                            SizedBox(width: 10),
                                            ElevatedButton.icon(
                                              icon: Icon(Icons.edit, size: 16),
                                              label: Text("Edit Data"),
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                                              onPressed: () => _showEditDialog(context, uid, nama, nim, pass),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  )
                                ],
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

  Widget _buildInfoRow(String label, String value, IconData icon, Color labelColor, Color valColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: labelColor),
          SizedBox(width: 10),
          Text("$label: ", style: TextStyle(color: labelColor)),
          Expanded(child: Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valColor, fontSize: 15))),
        ],
      ),
    );
  }

  void _deleteUser(BuildContext context, String uid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Hapus Pengguna?"),
        content: Text("Data mahasiswa ini akan dihapus dari daftar."),
        actions: [
          TextButton(child: Text("Batal"), onPressed: () => Navigator.pop(ctx)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Hapus", style: TextStyle(color: Colors.white)),
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(uid).delete();
              Navigator.pop(ctx);
            },
          )
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, String uid, String nama, String nim, String pass) {
    final nameCtrl = TextEditingController(text: nama);
    final nimCtrl = TextEditingController(text: nim);
    final passCtrl = TextEditingController(text: pass);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Edit Data Mahasiswa"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: "Nama Lengkap")),
            TextField(controller: nimCtrl, decoration: InputDecoration(labelText: "NIM")),
            TextField(controller: passCtrl, decoration: InputDecoration(labelText: "Password (Database Only)")),
            SizedBox(height: 5),
            Text("*Mengubah password disini hanya mengubah catatan database, bukan login asli.", style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(child: Text("Batal"), onPressed: () => Navigator.pop(ctx)),
          ElevatedButton(
            child: Text("Simpan Perubahan"),
            onPressed: () {
              FirebaseFirestore.instance.collection('users').doc(uid).update({
                'nama': nameCtrl.text,
                'nim': nimCtrl.text,
                'password': passCtrl.text, 
              });
              Navigator.pop(ctx);
            },
          )
        ],
      ),
    );
  }
}