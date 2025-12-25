import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_petugas.dart';
import 'dashboard_mahasiswa.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart'; 
import 'package:animate_do/animate_do.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  
  bool _isLoading = false;
  bool _isRegisterMode = false; 
  bool _isPasswordVisible = false; // <--- STATE BARU UNTUK VISIBILITY

  final Color primaryColor = Color(0xFF2962FF);

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orangeAccent),
            SizedBox(width: 10),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            child: Text("Oke, Mengerti", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      ),
    );
  }

  Future<void> _handleAuth() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showErrorDialog("Data Kurang", "Email dan Password wajib diisi.");
      return;
    }

    if (_isRegisterMode) {
      if (_namaController.text.isEmpty || _nimController.text.isEmpty) {
        _showErrorDialog("Data Kurang", "Nama dan NIM wajib diisi.");
        return;
      }
    }

    setState(() => _isLoading = true);

    // BYPASS DEMO (Hanya untuk darurat)
    if (_emailController.text.trim() == "admin" && _passwordController.text.trim() == "admin") {
       Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPetugas()));
       return;
    }
    
    try {
      UserCredential userCredential;
      
      if (_isRegisterMode) {
        // --- BAGIAN DAFTAR (REGISTER) ---
        userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'email': _emailController.text.trim(),
          'role': 'mahasiswa', 
          'nama': _namaController.text.trim(),
          'nim': _nimController.text.trim(),
          'password': _passwordController.text.trim(),
          // 'createdAt': FieldValue.serverTimestamp(), <--- DIHAPUS
        });
      } else {
        // --- BAGIAN MASUK (LOGIN) ---
        userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // Hapus Logic Update lastLogin
        // await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).update({'lastLogin': FieldValue.serverTimestamp()}); <--- DIHAPUS
      }

      // Cek Role & Redirect
      var userDoc = await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).get();

      if (userDoc.exists) {
        var data = userDoc.data() as Map<String, dynamic>;
        if (data['role'] == 'petugas') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPetugas()));
        } else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardMahasiswa(uid: userCredential.user!.uid)));
        }
      } else {
         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardMahasiswa(uid: userCredential.user!.uid)));
      }

    } on FirebaseAuthException catch (e) {
      String judul = "Gagal Masuk";
      String pesan = "Terjadi kesalahan: ${e.message}";
      if (e.code == 'email-already-in-use') pesan = "Email sudah terdaftar! Silakan Login.";
      else if (e.code == 'wrong-password') pesan = "Password salah.";
      else if (e.code == 'user-not-found') pesan = "Akun tidak ditemukan. Silakan Daftar.";
      else if (e.code == 'weak-password') pesan = "Password terlalu lemah.";
      
      _showErrorDialog(judul, pesan);
    } catch (e) {
      _showErrorDialog("Error", e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        bool isDark = mode == ThemeMode.dark;
        Color bgColor = isDark ? Color(0xFF121212) : Colors.white;
        Color textColor = isDark ? Colors.white : Color(0xFF333333);
        Color inputFillColor = isDark ? Color(0xFF1E1E1E) : Colors.grey[100]!;
        Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 20,
                  right: 20,
                  child: FadeInRight(
                    duration: Duration(milliseconds: 1000),
                    child: InkWell(
                      onTap: () {
                        themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode, 
                          color: isDark ? Colors.yellow : Colors.purple
                        ),
                      ),
                    ),
                  ),
                ),

                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElasticIn(
                          duration: Duration(seconds: 2),
                          child: Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                            child: Icon(Icons.school_rounded, size: 60, color: primaryColor),
                          ),
                        ),
                        SizedBox(height: 30),
                        
                        FadeInDown(
                          delay: Duration(milliseconds: 500),
                          child: Text(
                            _isRegisterMode ? "Buat Akun Baru" : "Selamat Datang",
                            style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: textColor),
                          ),
                        ),
                        FadeInDown(
                          delay: Duration(milliseconds: 700),
                          child: Text(
                            _isRegisterMode ? "Isi biodata lengkap Anda" : "Silakan login untuk mengambil antrian",
                            style: TextStyle(color: hintColor, fontSize: 14),
                          ),
                        ),
                        SizedBox(height: 40),

                        // --- FORM INPUT ---
                        
                        if (_isRegisterMode) ...[
                          FadeInUp(delay: Duration(milliseconds: 800), child: _buildTextField(_namaController, "Nama Lengkap", Icons.person_outline, false, textColor, inputFillColor)),
                          FadeInUp(delay: Duration(milliseconds: 900), child: _buildTextField(_nimController, "NIM Mahasiswa", Icons.badge_outlined, false, textColor, inputFillColor)),
                        ],

                        FadeInUp(
                          delay: Duration(milliseconds: 1000),
                          child: _buildTextField(_emailController, "Email Kampus", Icons.email_outlined, false, textColor, inputFillColor)
                        ),
                        
                        // INI INPUT PASSWORD DENGAN TOGGLE
                        FadeInUp(
                          delay: Duration(milliseconds: 1100),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: inputFillColor, 
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: TextField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible, // Kontrol Visibility
                              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[500]),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible ? Icons.visibility : Icons.visibility_off, 
                                    color: Colors.grey
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible; // Toggle State
                                    });
                                  },
                                ),
                                labelText: "Password",
                                labelStyle: TextStyle(color: Colors.grey[600]),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 20),

                        FadeInUp(
                          delay: Duration(milliseconds: 1200),
                          child: _isLoading 
                            ? CircularProgressIndicator(color: primaryColor) 
                            : SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  onPressed: _handleAuth, 
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 5,
                                    shadowColor: primaryColor.withOpacity(0.4),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                                  ),
                                  child: Text(
                                    _isRegisterMode ? "DAFTAR SEKARANG" : "MASUK APLIKASI", 
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)
                                  ),
                                ),
                              ),
                        ),
                        
                        SizedBox(height: 25),
                        
                        FadeInUp(
                          delay: Duration(milliseconds: 1300),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_isRegisterMode ? "Sudah punya akun? " : "Mahasiswa Baru? ", style: TextStyle(color: hintColor)),
                              GestureDetector(
                                onTap: () => setState(() => _isRegisterMode = !_isRegisterMode),
                                child: Text(
                                  _isRegisterMode ? "Login disini" : "Daftar disini",
                                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  // Helper untuk field umum (digunakan untuk Nama, NIM, Email)
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool isPassword, Color textColor, Color fillColor) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: fillColor, 
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey[500]),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }
}