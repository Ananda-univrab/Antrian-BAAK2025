import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart'; // PENTING: Untuk akses Mode Gelap

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifikasiSuara = true;
  
  @override
  Widget build(BuildContext context) {
    // Cek apakah sedang Mode Gelap
    bool isDarkMode = themeNotifier.value == ThemeMode.dark;
    
    // Warna Tema
    final Color primaryColor = Color(0xFF1565C0);
    final Color textColor = isDarkMode ? Colors.white : Colors.black;
    final Color cardColor = isDarkMode ? Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: isDarkMode ? Color(0xFF121212) : Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text("Pengaturan", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: isDarkMode ? Colors.black : primaryColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // --- BAGIAN AKUN DIHAPUS AGAR AMAN SAAT DEMO ---

          // LANGSUNG KE PREFERENSI
          Text("Preferensi Aplikasi", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Card(
            color: cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: primaryColor,
                  secondary: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.volume_up, color: Colors.green),
                  ),
                  title: Text("Notifikasi Suara", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                  subtitle: Text("Bunyi saat memanggil", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  value: _notifikasiSuara,
                  onChanged: (val) {
                    setState(() => _notifikasiSuara = val);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      backgroundColor: Colors.blue,
                      content: Text("Pengaturan suara disimpan")
                    ));
                  },
                ),
                Divider(height: 1),
                SwitchListTile(
                  activeColor: primaryColor,
                  secondary: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.purple[50], borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.dark_mode, color: Colors.purple),
                  ),
                  title: Text("Mode Gelap", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                  value: isDarkMode, 
                  onChanged: (val) {
                    // Ubah Tema Global
                    themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          
          SizedBox(height: 30),
          
          // INFO APLIKASI
          Center(
            child: Column(
              children: [
                Text("Sistem Antrian BAAK", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.grey)),
                Text("Versi 1.0.2 (Demo)", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            )
          )
        ],
      ),
    );
  }
}