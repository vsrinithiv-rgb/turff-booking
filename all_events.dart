import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int totalBookings = 0;
  String totalEarnings = "0.0";

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    if (token == null) {
      return;
    }

    final response = await http.get(
      Uri.parse(dashboardUrl),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        totalBookings = data["total_bookings"];
        totalEarnings = data["total_earnings"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load dashboard data")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Dashboard")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Card for Total Bookings
            Card(
              elevation: 4.0,
              margin: EdgeInsets.symmetric(vertical: 8.0),
              child: ListTile(
                leading: Icon(Icons.book, size: 40, color: Colors.blue),
                title: Text("Total Bookings", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("$totalBookings", style: TextStyle(fontSize: 24)),
              ),
            ),
            // Card for Total Earnings
            Card(
              elevation: 4.0,
              margin: EdgeInsets.symmetric(vertical: 8.0),
              child: ListTile(
                leading: Icon(Icons.attach_money, size: 40, color: Colors.green),
                title: Text("Total Earnings", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("\₹ ${totalEarnings}", style: TextStyle(fontSize: 24)),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: fetchDashboardData,
              child: Text("Refresh Data"),
            ),
          ],
        ),
      ),
    );
  }
}
