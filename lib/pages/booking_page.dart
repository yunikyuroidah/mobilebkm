import 'dart:async';
import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/api_service.dart';
import 'dashboard_page.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() =>
      _BookingPageState();
}

class _BookingPageState
    extends State<BookingPage> {
  final ApiService apiService =
  ApiService();

  List<BookingModel> bookingList = [];

  bool isLoading = true;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    fetchBookings();

    // AUTO REFRESH
    _timer = Timer.periodic(
      const Duration(seconds: 5),
          (timer) {
        fetchBookings(
          isAutoRefresh: true,
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ================= FETCH =================
  Future<void> fetchBookings({
    bool isAutoRefresh = false,
  }) async {
    try {
      final data =
      await apiService.getBookings();

      if (!mounted) return;

      final newData = data
          .map(
            (e) =>
            BookingModel.fromJson(e),
      )
          .toList();

      // BIAR TIDAK REBUILD KALAU DATA SAMA
      if (isAutoRefresh &&
          newData.length ==
              bookingList.length) {
        return;
      }

      setState(() {
        bookingList = newData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      if (!isAutoRefresh) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content:
            Text('Error: $e'),
          ),
        );
      }
    }
  }

  // ================= FORMAT RUPIAH =================
  String formatRupiah(
      String number) {
    try {
      final value = int.parse(
        number.split('.').first,
      );

      return value
          .toString()
          .replaceAllMapped(
        RegExp(
            r'\B(?=(\d{3})+(?!\d))'),
            (match) => ".",
      );
    } catch (e) {
      return number;
    }
  }

  // ================= INFO ROW =================
  Widget buildInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 8),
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
                    style:
                    const TextStyle(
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
  Widget buildBookingCard(
      BookingModel item) {
    return Container(
      margin:
      const EdgeInsets.symmetric(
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
            Colors.black.withOpacity(
              0.08,
            ),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding:
        const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.all(
                    12,
                  ),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient:
                    LinearGradient(
                      colors: [
                        Color(0xFF4A90E2),
                        Color(0xFF6FB1FF),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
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
                        item.nama,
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
                          color: const Color(
                            0xFF4A90E2,
                          ).withOpacity(0.1),
                          borderRadius:
                          BorderRadius
                              .circular(
                            20,
                          ),
                        ),
                        child: const Text(
                          'Booking Active',
                          style: TextStyle(
                            color: Color(
                              0xFF4A90E2,
                            ),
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
              Icons.business,
              "Perusahaan",
              item.perusahaan,
            ),

            buildInfoRow(
              Icons.work,
              "Produk",
              item.produk,
            ),

            buildInfoRow(
              Icons.timer,
              "Durasi",
              item.durasi,
            ),

            buildInfoRow(
              Icons.date_range,
              "Tanggal",
              item.tanggalBooking,
            ),

            buildInfoRow(
              Icons.location_on,
              "Alamat",
              item.alamat,
            ),

            const SizedBox(height: 14),

            // HARGA & WHATSAPP
            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,
              children: [
                Container(
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green
                        .withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(
                      14,
                    ),
                  ),
                  child: Text(
                    "Rp ${formatRupiah(item.harga)}",
                    style:
                    const TextStyle(
                      fontSize: 14,
                      fontWeight:
                      FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),

                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      size: 18,
                      color: Colors.blueGrey,
                    ),

                    const SizedBox(width: 6),

                    Text(
                      item.whatsapp,
                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Divider(),

            const SizedBox(height: 6),

            Text(
              "Dibuat: ${item.createdAt}",
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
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
          'Data Booking',
          style: TextStyle(
            fontWeight: FontWeight.bold,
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
                        .withOpacity(0.2),
                    shape:
                    BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_month,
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
                        'Monitoring Booking',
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
                        'Pantau seluruh data booking pelanggan',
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

          // LIST
          Expanded(
            child: isLoading
                ? const Center(
              child:
              CircularProgressIndicator(),
            )
                : bookingList.isEmpty
                ? RefreshIndicator(
              onRefresh:
              fetchBookings,
              child: ListView(
                children: const [
                  SizedBox(
                      height:
                      250),
                  Center(
                    child: Text(
                      'Data booking kosong',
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
              fetchBookings,
              child:
              ListView.builder(
                padding:
                const EdgeInsets
                    .only(
                  bottom: 20,
                ),
                itemCount:
                bookingList
                    .length,
                itemBuilder:
                    (context,
                    index) {
                  return buildBookingCard(
                    bookingList[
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