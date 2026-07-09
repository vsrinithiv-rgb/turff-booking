import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/screens/add_turf.dart';
import 'package:turf_booking1/screens/admin_bookings.dart';
import 'package:turf_booking1/screens/admin_home.dart';
import 'package:turf_booking1/screens/all_events.dart';
import 'package:turf_booking1/screens/all_turf.dart';
import 'package:turf_booking1/screens/create_event.dart';
import 'package:turf_booking1/screens/login.dart';

class AdminHomeScreen extends StatefulWidget {
  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    AdminDashboard(),
    AddTurfScreen(),
    AllTurfScreen(),
    AdminBookingsScreen(),
    ViewAllEventsScreen()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      Navigator.pop(context); // Close drawer on selection
    });
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("access_token");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Panel")),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.admin_panel_settings, size: 50, color: Colors.white),
                  SizedBox(height: 10),
                  Text("Admin Panel", style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text("Home"),
              onTap: () => _onItemTapped(0),
            ),
            ListTile(
              leading: Icon(Icons.add),
              title: Text("Add Turf"),
              onTap: () => _onItemTapped(1),
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text("All Turf"),
              onTap: () => _onItemTapped(2),
            ),
            ListTile(
              leading: Icon(Icons.book),
              title: Text("Bookings"),
              onTap: () => _onItemTapped(3),
            ),

            ListTile(
              leading: Icon(Icons.event),
              title: Text("All Event"),
              onTap: () => _onItemTapped(4),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: _screens[_selectedIndex],
    );
  }
}
