import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import 'dashboard_page.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final ApiService apiService = ApiService();

  List<UserModel> users = [];
  List<UserModel> filteredUsers = [];

  bool isLoading = true;

  final TextEditingController searchC =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }

  // ================= FETCH =================
  Future<void> fetchUsers() async {
    try {
      final data = await apiService.getUsers();

      if (!mounted) return;

      setState(() {
        users = data;
        filteredUsers = users;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  // ================= SEARCH =================
  void searchUser(String keyword) {
    final results = users.where((user) {
      final name =
      (user.name ?? '').toLowerCase();

      final email =
      (user.email ?? '').toLowerCase();

      return name.contains(
          keyword.toLowerCase()) ||
          email.contains(
              keyword.toLowerCase());
    }).toList();

    setState(() {
      filteredUsers = results;
    });
  }

  // ================= FORM =================
  Future<void> showUserForm({
    UserModel? user,
  }) async {
    final nameController =
    TextEditingController(
      text: user?.name ?? '',
    );

    final emailController =
    TextEditingController(
      text: user?.email ?? '',
    );

    final passwordController =
    TextEditingController();

    String role = user?.role ?? 'admin';

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),

          title: Text(
            user == null
                ? 'Tambah User'
                : 'Edit User',
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                // NAMA
                TextField(
                  controller:
                  nameController,
                  decoration:
                  InputDecoration(
                    labelText: 'Nama',
                    prefixIcon:
                    const Icon(
                      Icons.person,
                    ),
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                    height: 14),

                // EMAIL
                TextField(
                  controller:
                  emailController,
                  decoration:
                  InputDecoration(
                    labelText: 'Email',
                    prefixIcon:
                    const Icon(
                      Icons.email,
                    ),
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                    height: 14),

                // PASSWORD
                TextField(
                  controller:
                  passwordController,
                  obscureText: true,
                  decoration:
                  InputDecoration(
                    labelText:
                    user == null
                        ? 'Password'
                        : 'Password baru (opsional)',
                    prefixIcon:
                    const Icon(
                      Icons.lock,
                    ),
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                      context),
              child:
              const Text('Batal'),
            ),

            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                const Color(
                  0xFF4A90E2,
                ),
                foregroundColor:
                Colors.white,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius
                      .circular(
                    12,
                  ),
                ),
              ),

              onPressed: () async {
                try {
                  final name =
                  nameController.text
                      .trim();

                  final email =
                  emailController.text
                      .trim();

                  final password =
                  passwordController
                      .text
                      .trim();

                  if (name.isEmpty ||
                      email.isEmpty) {
                    ScaffoldMessenger.of(
                        context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Nama dan email wajib diisi',
                        ),
                      ),
                    );
                    return;
                  }

                  // ADD USER
                  if (user == null) {
                    if (password
                        .isEmpty) {
                      ScaffoldMessenger.of(
                          context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Password wajib diisi',
                          ),
                        ),
                      );
                      return;
                    }

                    await apiService
                        .addUser(
                      name: name,
                      email: email,
                      password:
                      password,
                      role: role,
                    );
                  }

                  // UPDATE USER
                  else {
                    await apiService
                        .updateUser(
                      id: user.id,
                      name: name,
                      email: email,
                      role: role,
                      password:
                      password,
                    );
                  }

                  if (!mounted) return;

                  Navigator.pop(
                      context);

                  await fetchUsers();

                  ScaffoldMessenger.of(
                      context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        user == null
                            ? 'User berhasil ditambah'
                            : 'User berhasil diupdate',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(
                      context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        'Gagal: $e',
                      ),
                    ),
                  );
                }
              },

              child:
              const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // ================= DELETE =================
  Future<void> deleteUser(
      UserModel user) async {
    try {
      await apiService.deleteUser(
          user.id);

      fetchUsers();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text('User dihapus'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error hapus: $e',
          ),
        ),
      );
    }
  }

  // ================= CARD =================
  Widget buildUserCard(
      UserModel user) {
    final name = user.name ?? '';

    return Container(
      margin:
      const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 8,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.06),
            blurRadius: 12,
            offset:
            const Offset(0, 4),
          ),
        ],
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(16),

        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            Container(
              width: 56,
              height: 56,

              decoration:
              const BoxDecoration(
                shape: BoxShape.circle,
                gradient:
                LinearGradient(
                  colors: [
                    Color(0xFF4A90E2),
                    Color(0xFF6FB1FF),
                  ],
                ),
              ),

              child: Center(
                child: Text(
                  name.isNotEmpty
                      ? name
                      .substring(0, 1)
                      .toUpperCase()
                      : '?',

                  style:
                  const TextStyle(
                    color:
                    Colors.white,
                    fontSize: 22,
                    fontWeight:
                    FontWeight
                        .bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,

                children: [
                  Text(
                    name.isNotEmpty
                        ? name
                        : 'No Name',

                    style:
                    const TextStyle(
                      fontSize: 17,
                      fontWeight:
                      FontWeight
                          .bold,
                    ),
                  ),

                  const SizedBox(
                      height: 6),

                  Row(
                    children: [
                      const Icon(
                        Icons.email,
                        size: 16,
                        color:
                        Colors.grey,
                      ),

                      const SizedBox(
                          width: 6),

                      Expanded(
                        child: Text(
                          user.email ??
                              '-',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 6),

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .admin_panel_settings,
                        size: 16,
                        color:
                        Colors.grey,
                      ),

                      const SizedBox(
                          width: 6),

                      Text(
                        user.role ??
                            '-',
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 6),

                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color:
                        Colors.grey,
                      ),

                      const SizedBox(
                          width: 6),

                      Expanded(
                        child: Text(
                          user.createdAt ??
                              '-',

                          style:
                          const TextStyle(
                            color:
                            Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            PopupMenuButton(
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius
                    .circular(
                  14,
                ),
              ),

              onSelected: (value) {
                if (value == 'edit') {
                  showUserForm(
                      user: user);
                }

                if (value ==
                    'delete') {
                  deleteUser(user);
                }
              },

              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xFFF5F9FF),

      appBar: AppBar(
        elevation: 0,
        backgroundColor:
        Colors.transparent,
        foregroundColor:
        Colors.black,

        title: const Text(
          'Data User',
          style: TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),

        leading: IconButton(
          icon:
          const Icon(Icons.arrow_back),

          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const DashboardPage(),
              ),
                  (route) => false,
            );
          },
        ),
      ),

      floatingActionButton:
      FloatingActionButton(
        backgroundColor:
        const Color(0xFF4A90E2),

        onPressed: () =>
            showUserForm(),

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: Column(
        children: [
          // HEADER
          Container(
            margin:
            const EdgeInsets.symmetric(
              horizontal: 18,
            ),

            padding:
            const EdgeInsets.all(22),

            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(
                24,
              ),

              gradient:
              const LinearGradient(
                colors: [
                  Color(0xFF4A90E2),
                  Color(0xFF6FB1FF),
                ],
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.blue
                      .withOpacity(0.25),
                  blurRadius: 14,
                  offset:
                  const Offset(0, 6),
                ),
              ],
            ),

            child: Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.all(
                    14,
                  ),

                  decoration:
                  BoxDecoration(
                    color: Colors.white
                        .withOpacity(
                      0.2,
                    ),
                    shape:
                    BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.people,
                    color:
                    Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [
                      Text(
                        'Manajemen User',
                        style: TextStyle(
                          color:
                          Colors.white,
                          fontSize: 20,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        'Kelola data admin dan pengguna',
                        style: TextStyle(
                          color:
                          Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // SEARCH
          Padding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 18,
            ),

            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(
                  18,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withOpacity(0.05),
                    blurRadius: 10,
                    offset:
                    const Offset(0, 4),
                  ),
                ],
              ),

              child: TextField(
                controller: searchC,

                onChanged: (value) {
                  searchUser(value);
                  setState(() {});
                },

                decoration:
                InputDecoration(
                  hintText:
                  'Cari nama / email...',

                  prefixIcon:
                  const Icon(
                    Icons.search,
                  ),

                  suffixIcon:
                  searchC.text
                      .isNotEmpty
                      ? IconButton(
                    icon:
                    const Icon(
                      Icons.clear,
                    ),
                    onPressed:
                        () {
                      searchC.clear();

                      searchUser(
                          '');

                      setState(
                              () {});
                    },
                  )
                      : null,

                  border:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      18,
                    ),
                    borderSide:
                    BorderSide.none,
                  ),

                  enabledBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      18,
                    ),
                    borderSide:
                    BorderSide.none,
                  ),

                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      18,
                    ),
                    borderSide:
                    const BorderSide(
                      color:
                      Color(0xFF4A90E2),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // LIST
          Expanded(
            child: isLoading
                ? const Center(
              child:
              CircularProgressIndicator(),
            )
                : filteredUsers
                .isEmpty
                ? RefreshIndicator(
              onRefresh:
              fetchUsers,
              child: ListView(
                children: const [
                  SizedBox(
                      height:
                      250),

                  Center(
                    child: Text(
                      'User tidak ditemukan',
                      style:
                      TextStyle(
                        fontSize:
                        16,
                      ),
                    ),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh:
              fetchUsers,

              child:
              ListView.builder(
                padding:
                const EdgeInsets
                    .only(
                  bottom: 90,
                ),

                itemCount:
                filteredUsers
                    .length,

                itemBuilder:
                    (context,
                    index) {
                  return buildUserCard(
                    filteredUsers[
                    index],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}