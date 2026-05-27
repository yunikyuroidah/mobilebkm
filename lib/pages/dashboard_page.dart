import 'dart:async';
import 'package:flutter/material.dart';
import 'users_page.dart';
import 'riwayat_login_page.dart';
import 'login_page.dart';
import 'booking_page.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
const DashboardPage({super.key});

@override
State<DashboardPage> createState() =>
_DashboardPageState();
}

class _DashboardPageState
extends State<DashboardPage> {
final apiService = ApiService();

bool isLoading = true;

Map<String, dynamic> dashboardData =
{};

Timer? _timer;

@override
void initState() {
super.initState();

fetchDashboard();

_timer = Timer.periodic(
const Duration(seconds: 5),
(timer) {
fetchDashboard(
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
Future<void> fetchDashboard({
bool isAutoRefresh = false,
}) async {
try {
final data = await apiService
    .getDashboardSummary();

if (!mounted) return;

setState(() {
dashboardData = data;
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
content: Text(
'Error dashboard: $e',
),
),
);
}
}
}

// ================= DASHBOARD CARD =================
Widget buildDashboardCard({
required String title,
required String value,
required IconData icon,
required List<Color> colors,
}) {
return Container(
margin: const EdgeInsets.only(
bottom: 18,
),
padding: const EdgeInsets.all(22),
decoration: BoxDecoration(
borderRadius:
BorderRadius.circular(24),
gradient: LinearGradient(
colors: colors,
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
boxShadow: [
BoxShadow(
color: colors.first
    .withOpacity(0.25),
blurRadius: 14,
offset: const Offset(0, 8),
),
],
),
child: Row(
children: [
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: Colors.white
    .withOpacity(0.15),
shape: BoxShape.circle,
),
child: Icon(
icon,
color: Colors.white,
size: 30,
),
),

const SizedBox(width: 18),

Expanded(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(
title,
style: const TextStyle(
color: Colors.white,
fontSize: 15,
fontWeight: FontWeight.w500,
),
),

const SizedBox(height: 8),

Text(
value,
style: const TextStyle(
color: Colors.white,
fontSize: 32,
fontWeight: FontWeight.bold,
),
),
],
),
),
],
),
);
}

// ================= MENU ITEM =================
Widget buildMenuItem({
required IconData icon,
required String title,
required VoidCallback onTap,
}) {
return ListTile(
leading: Container(
padding:
const EdgeInsets.all(10),
decoration: BoxDecoration(
color: const Color(
0xFF1565C0,
).withOpacity(0.1),
borderRadius:
BorderRadius.circular(
12,
),
),
child: Icon(
icon,
color: const Color(
0xFF1565C0,
),
),
),
title: Text(
title,
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
trailing: const Icon(
Icons.arrow_forward_ios,
size: 16,
),
onTap: onTap,
);
}

@override
Widget build(BuildContext context) {
final totalAdmin =
(dashboardData['total_admin'] ??
0)
    .toString();

final totalRiwayatLogin =
(dashboardData[
'total_riwayat_login'] ??
0)
    .toString();

final totalBooking =
(dashboardData['total_booking'] ??
0)
    .toString();

return Scaffold(
backgroundColor:
const Color(0xFFF5F9FF),

appBar: AppBar(
elevation: 0,
backgroundColor:
Colors.transparent,
foregroundColor: Colors.black,

title: const Text(
'Dashboard',
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

// ================= DRAWER =================
drawer: Drawer(
shape:
const RoundedRectangleBorder(
borderRadius:
BorderRadius.horizontal(
right: Radius.circular(28),
),
),
child: Column(
children: [
Container(
width: double.infinity,
padding:
const EdgeInsets.only(
top: 60,
left: 24,
right: 24,
bottom: 24,
),
decoration:
const BoxDecoration(
gradient:
LinearGradient(
colors: [
Color(0xFF1565C0),
Color(0xFF42A5F5),
],
),
borderRadius:
BorderRadius.only(
bottomLeft:
Radius.circular(
28,
),
bottomRight:
Radius.circular(
28,
),
),
),
child: Column(
crossAxisAlignment:
CrossAxisAlignment
    .start,
children: [
Container(
padding:
const EdgeInsets
    .all(16),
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
Icons.business,
color:
Colors.white,
size: 36,
),
),

const SizedBox(
height: 18),

const Text(
'BKM Construction',
style: TextStyle(
color:
Colors.white,
fontSize: 24,
fontWeight:
FontWeight
    .bold,
),
),

const SizedBox(
height: 6),

const Text(
'Management Dashboard',
style: TextStyle(
color:
Colors.white70,
),
),
],
),
),

const SizedBox(height: 10),

buildMenuItem(
icon: Icons.people,
title: 'Users',
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const UsersPage(),
),
);
},
),

buildMenuItem(
icon: Icons.history,
title: 'Riwayat Login',
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const RiwayatLoginPage(),
),
);
},
),

buildMenuItem(
icon: Icons.book_online,
title: 'Booking',
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const BookingPage(),
),
);
},
),

const Spacer(),

const Divider(),

buildMenuItem(
icon: Icons.logout,
title: 'Logout',
onTap: () {
Navigator
    .pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (_) =>
const LoginPage(),
),
(route) => false,
);
},
),

const SizedBox(height: 20),
],
),
),

// ================= BODY =================
body: isLoading
? const Center(
child:
CircularProgressIndicator(),
)
    : RefreshIndicator(
onRefresh:
fetchDashboard,
child: ListView(
padding:
const EdgeInsets.all(
20,
),
children: [
// HEADER
Container(
padding:
const EdgeInsets
    .all(24),
decoration:
BoxDecoration(
borderRadius:
BorderRadius
    .circular(
28,
),
gradient:
const LinearGradient(
colors: [
Color(
0xFF1565C0),
Color(
0xFF42A5F5),
],
),
boxShadow: [
BoxShadow(
color: Colors
    .blue
    .withOpacity(
0.25,
),
blurRadius:
16,
offset:
const Offset(
0,
8,
),
),
],
),
child: Row(
children: [
Container(
padding:
const EdgeInsets
    .all(
16,
),
decoration:
BoxDecoration(
color: Colors
    .white
    .withOpacity(
0.2,
),
shape: BoxShape
    .circle,
),
child: const Icon(
Icons
    .dashboard_customize,
color: Colors
    .white,
size: 36,
),
),

const SizedBox(
width: 18),

const Expanded(
child: Column(
crossAxisAlignment:
CrossAxisAlignment
    .start,
children: [
Text(
'Selamat Datang SuperAdmin',
style:
TextStyle(
color:
Colors.white,
fontSize:
24,
fontWeight:
FontWeight.bold,
),
),

SizedBox(
height:
6),

Text(
'Pantau seluruh aktivitas sistem secara realtime',
style:
TextStyle(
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

const SizedBox(height: 28),

// TOTAL ADMIN
buildDashboardCard(
title: 'Total Admin',
value: totalAdmin,
icon:
Icons.admin_panel_settings,
colors: const [
Color(0xFF1565C0),
Color(0xFF42A5F5),
],
),

// RIWAYAT LOGIN
buildDashboardCard(
title: 'Riwayat Login',
value: totalRiwayatLogin,
icon: Icons.history,
colors: const [
Color(0xFF6A1B9A),
Color(0xFFAB47BC),
],
),

// TOTAL BOOKING
buildDashboardCard(
title: 'Total Booking',
value: totalBooking,
icon: Icons.book_online,
colors: const [
Color(0xFF00695C),
Color(0xFF26A69A),
],
),
],
),
),
);
}
}
