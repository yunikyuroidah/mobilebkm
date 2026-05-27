import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/api_service.dart';
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends State<LoginPage> {
  final emailC = TextEditingController();
  final passwordC =
  TextEditingController();

  final ApiService apiService =
  ApiService();

  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  // ================= LOGIN =================
  void login() async {
    if (emailC.text.isEmpty ||
        passwordC.text.isEmpty) {
      showMessage(
          'Email & Password wajib diisi');
      return;
    }

    setState(() => isLoading = true);

    try {
      final result =
      await apiService.login(
        emailC.text.trim(),
        passwordC.text.trim(),
      );

      if (!mounted) return;

      setState(() => isLoading = false);

      print("HASIL LOGIN: $result");

      if (result is! Map) {
        showMessage(
            'Response tidak valid dari server');
        return;
      }

      if (result['status'] ==
          'success' &&
          result['user'] != null) {
        final role =
        (result['user']['role'] ??
            '')
            .toString()
            .toLowerCase();

        print("ROLE: $role");

        if (role == 'superadmin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
              const DashboardPage(),
            ),
          );
        } else {
          showMessage(
              'Akses ditolak (bukan super admin)');
        }
      } else if (result['status'] ==
          'wrong_password') {
        showMessage('Password salah');
      } else if (result['status'] ==
          'email_not_found') {
        showMessage(
            'Email tidak ditemukan');
      } else {
        showMessage(
          result['message'] ??
              'Terjadi kesalahan',
        );
      }
    } catch (e) {
      setState(() => isLoading = false);

      showMessage('Error: $e');
    }
  }

  // ================= SNACKBAR =================
  void showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A8A),
              Color(0xFF3B82F6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.all(24),

              child: Container(
                constraints:
                const BoxConstraints(
                  maxWidth: 420,
                ),

                padding:
                const EdgeInsets.all(28),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                      28),

                  boxShadow: const [
                    BoxShadow(
                      color:
                      Colors.black26,
                      blurRadius: 25,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),

                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,

                  children: [
                    // ================= LOGO =================
                    Container(
                      width: 100,
                      height: 100,

                      decoration:
                      BoxDecoration(
                        color: const Color(
                            0xFFEAF2FF),

                        borderRadius:
                        BorderRadius
                            .circular(
                            30),
                      ),

                      child: const Icon(
                        Icons
                            .engineering,
                        size: 55,
                        color:
                        Color(0xFF2563EB),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    // ================= TITLE =================
                    const Text(
                      'PT Berkah Karya Mansyur',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight:
                        FontWeight.bold,
                        color: Color(
                            0xFF0F172A),
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Silakan login',
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        color:
                        Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(
                        height: 30),

                    // ================= EMAIL =================
                    TextField(
                      controller: emailC,

                      keyboardType:
                      TextInputType
                          .emailAddress,

                      decoration:
                      InputDecoration(
                        hintText:
                        'Masukkan email',

                        labelText:
                        'Email',

                        prefixIcon:
                        const Icon(
                          Icons.email,
                        ),

                        filled: true,

                        fillColor:
                        const Color(
                            0xFFF8FAFC),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          BorderSide
                              .none,
                        ),

                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          BorderSide
                              .none,
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          const BorderSide(
                            color: Color(
                                0xFF2563EB),
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    // ================= PASSWORD =================
                    TextField(
                      controller:
                      passwordC,

                      obscureText:
                      obscurePassword,

                      decoration:
                      InputDecoration(
                        hintText:
                        'Masukkan password',

                        labelText:
                        'Password',

                        prefixIcon:
                        const Icon(
                          Icons.lock,
                        ),

                        suffixIcon:
                        IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons
                                .visibility_off
                                : Icons
                                .visibility,
                          ),

                          onPressed: () {
                            setState(() {
                              obscurePassword =
                              !obscurePassword;
                            });
                          },
                        ),

                        filled: true,

                        fillColor:
                        const Color(
                            0xFFF8FAFC),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          BorderSide
                              .none,
                        ),

                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          BorderSide
                              .none,
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16),

                          borderSide:
                          const BorderSide(
                            color: Color(
                                0xFF2563EB),
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 28),

                    // ================= BUTTON =================
                    SizedBox(
                      width:
                      double.infinity,
                      height: 55,

                      child:
                      ElevatedButton(
                        onPressed:
                        isLoading
                            ? null
                            : login,

                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          const Color(
                              0xFF2563EB),

                          foregroundColor:
                          Colors.white,

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                16),
                          ),
                        ),

                        child: isLoading
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child:
                          CircularProgressIndicator(
                            color:
                            Colors.white,
                            strokeWidth:
                            2,
                          ),
                        )
                            : const Text(
                          'Login',
                          style:
                          TextStyle(
                            fontSize:
                            16,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    // ================= FOOTER =================
                    const Text(
                      '© 2026 BKM Construction',
                      style: TextStyle(
                        color:
                        Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}