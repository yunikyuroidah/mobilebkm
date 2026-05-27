import 'package:flutter/material.dart';
import '../models/riwayat_login_model.dart';
import '../services/api_service.dart';
import 'dashboard_page.dart';

class RiwayatLoginPage extends StatefulWidget {
  const RiwayatLoginPage({super.key});

  @override
  State<RiwayatLoginPage> createState() =>
      _RiwayatLoginPageState();
}

class _RiwayatLoginPageState
    extends State<RiwayatLoginPage> {
  final ApiService apiService = ApiService();

  List<RiwayatLoginModel> riwayatList = [];
  List<RiwayatLoginModel> filteredList = [];

  final TextEditingController searchC =
  TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRiwayatLogin();
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }

  // ================= FETCH DATA =================
  Future<void> fetchRiwayatLogin() async {
    try {
      final data = await apiService.getLoginAttempts();

      if (!mounted) return;

      setState(() {
        riwayatList = data
            .map((e) => RiwayatLoginModel.fromJson(e))
            .toList();

        filteredList = riwayatList;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal ambil data: $e'),
        ),
      );
    }
  }

  // ================= SEARCH =================
  void searchData(String keyword) {
    final results = riwayatList.where((item) {
      return item.ipAddress
          .toLowerCase()
          .contains(keyword.toLowerCase());
    }).toList();

    setState(() {
      filteredList = results;
    });
  }

  // ================= UNBLOCK =================
  Future<void> unblockIp(String ip) async {
    try {
      final success = await apiService.unblockIp(ip);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('IP berhasil di-unblock'),
          ),
        );

        fetchRiwayatLogin();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal unblock IP'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  // ================= FORMAT =================
  String formatBlocked(String? value) {
    if (value == null ||
        value.toString().toLowerCase() == 'null' ||
        value.isEmpty) {
      return '-';
    }

    return value;
  }

  // ================= INFO ROW =================
  Widget buildInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.blueGrey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CARD =================
  Widget buildRiwayatCard(
      RiwayatLoginModel item) {
    final isBlocked =
        item.blockedUntil != null &&
            item.blockedUntil
                .toString()
                .toLowerCase() !=
                'null' &&
            item.blockedUntil
                .toString()
                .isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        borderRadius:
        BorderRadius.circular(22),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isBlocked
                          ? [
                        Colors.red,
                        Colors.redAccent,
                      ]
                          : [
                        const Color(
                            0xFF4A90E2),
                        const Color(
                            0xFF6FB1FF),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.security,
                    color: Colors.white,
                    size: 24,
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
                        item.ipAddress,
                        style:
                        const TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),

                      const SizedBox(
                          height: 4),

                      Container(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration:
                        BoxDecoration(
                          color: isBlocked
                              ? Colors.red
                              .withOpacity(
                              0.1)
                              : Colors.green
                              .withOpacity(
                              0.1),
                          borderRadius:
                          BorderRadius
                              .circular(
                              20),
                        ),
                        child: Text(
                          isBlocked
                              ? 'Blocked'
                              : 'Active',
                          style:
                          TextStyle(
                            color: isBlocked
                                ? Colors.red
                                : Colors.green,
                            fontWeight:
                            FontWeight
                                .bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // INFO
            buildInfoRow(
              Icons.refresh,
              "Attempts",
              item.attempts.toString(),
            ),

            buildInfoRow(
              Icons.block,
              "Blocked Until",
              formatBlocked(
                  item.blockedUntil),
            ),

            buildInfoRow(
              Icons.access_time,
              "Created",
              item.createdAt,
            ),

            buildInfoRow(
              Icons.update,
              "Updated",
              item.updatedAt,
            ),

            const SizedBox(height: 14),

            // BUTTON
            Align(
              alignment:
              Alignment.centerRight,
              child: isBlocked
                  ? ElevatedButton.icon(
                style:
                ElevatedButton
                    .styleFrom(
                  elevation: 0,
                  backgroundColor:
                  Colors.red,
                  foregroundColor:
                  Colors.white,
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                        14),
                  ),
                ),
                icon: const Icon(
                  Icons.lock_open,
                  size: 18,
                ),
                label:
                const Text(
                    "Unblock"),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder:
                        (context) =>
                        AlertDialog(
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                18),
                          ),
                          title:
                          const Text(
                            'Unblock IP',
                          ),
                          content:
                          Text(
                            'Yakin buka blokir IP ${item.ipAddress}?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(
                                      context),
                              child:
                              const Text(
                                'Batal',
                              ),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () {
                                Navigator.pop(
                                    context);

                                unblockIp(
                                  item.ipAddress,
                                );
                              },
                              child:
                              const Text(
                                'Unblock',
                              ),
                            ),
                          ],
                        ),
                  );
                },
              )
                  : const Text(
                "IP Aman",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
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
        foregroundColor: Colors.black,

        title: const Text(
          'Riwayat Login',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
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
              BorderRadius.circular(24),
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
                  const EdgeInsets.all(14),
                  decoration:
                  BoxDecoration(
                    color: Colors.white
                        .withOpacity(0.2),
                    shape:
                    BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.security,
                    color: Colors.white,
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
                        'Monitoring Login',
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
                        'Pantau aktivitas login dan keamanan IP',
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
                    18),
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
                onChanged: searchData,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText:
                  'Cari IP Address...',
                  prefixIcon:
                  const Icon(Icons.search),

                  suffixIcon:
                  searchC.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(
                        Icons.clear),
                    onPressed: () {
                      searchC.clear();
                      searchData('');
                    },
                  )
                      : null,

                  contentPadding:
                  const EdgeInsets
                      .symmetric(
                    vertical: 16,
                  ),

                  border:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(18),
                    borderSide:
                    BorderSide.none,
                  ),

                  enabledBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(18),
                    borderSide:
                    BorderSide.none,
                  ),

                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(18),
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
                : filteredList.isEmpty
                ? RefreshIndicator(
              onRefresh:
              fetchRiwayatLogin,
              child: ListView(
                children: const [
                  SizedBox(
                      height: 250),
                  Center(
                    child: Text(
                      'Data tidak ditemukan',
                      style:
                      TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh:
              fetchRiwayatLogin,
              child:
              ListView.builder(
                padding:
                const EdgeInsets
                    .only(
                  bottom: 20,
                ),
                itemCount:
                filteredList
                    .length,
                itemBuilder:
                    (context,
                    index) {
                  return buildRiwayatCard(
                    filteredList[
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