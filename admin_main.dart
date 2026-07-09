import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';

class AdminBookingsScreen extends StatefulWidget {
  @override
  _AdminBookingsScreenState createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<dynamic> _bookings = [];

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _accessToken = prefs.getString("access_token");

    final response = await http.get(
      Uri.parse(adminBookingsUrl),
      headers: {"Authorization": "Bearer $_accessToken"},
    );

    if (response.statusCode == 200) {
      setState(() {
        _bookings = jsonDecode(response.body)["bookings"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load bookings")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("All Bookings")),
      body: _bookings.isEmpty
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          var booking = _bookings[index];
          return Card(
            margin: EdgeInsets.all(8),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking["turf"],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text("User: ${booking["user"]}"),
                  Text("Date: ${booking["date"]}"),
                  Text("Time: ${booking["time"]}"),
                  Text("Amount: ₹${booking["amount"]}"),
                  Text(
                    "Payment: ${booking["payment"]["payment_status"]}",
                    style: TextStyle(
                      color: booking["payment"]["payment_status"] == "Paid" ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
