class BookingModel {
  final String id;
  final String nama;
  final String perusahaan;
  final String alamat;
  final String tanggalBooking;
  final String durasi;
  final String produk;
  final String harga;
  final String whatsapp;
  final String createdAt;
  final String updatedAt;

  BookingModel({
    required this.id,
    required this.nama,
    required this.perusahaan,
    required this.alamat,
    required this.tanggalBooking,
    required this.durasi,
    required this.produk,
    required this.harga,
    required this.whatsapp,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'].toString(),
      nama: json['nama'] ?? '',
      perusahaan: json['perusahaan'] ?? '',
      alamat: json['alamat'] ?? '',
      tanggalBooking: json['tanggal_booking'] ?? '',
      durasi: json['durasi'] ?? '',
      produk: json['nama_produk_jasa'] ?? '',
      harga: json['harga'].toString(),
      whatsapp: json['nomer_whatsapp'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}