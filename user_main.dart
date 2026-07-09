import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:turf_booking1/const.dart';
import 'package:turf_booking1/screens/booking.dart';

class TurfDetailsScreen extends StatefulWidget {
  @override
  _TurfDetailsScreenState createState() => _TurfDetailsScreenState();

  final int trufId;

  const TurfDetailsScreen({super.key, required this.trufId});
}

class _TurfDetailsScreenState extends State<TurfDetailsScreen> {
  Map<String, dynamic>? turf;
  bool isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    int turfId = widget.trufId;
    fetchTurfDetails(turfId).then((data) {
      setState(() {
        turf = data;
        isLoading = false;
      });
    }).catchError((error) {
      print("Error fetching turf details: $error");
      setState(() {
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Turf Details")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : turf == null
              ? Center(child: Text("Failed to load turf details"))
              : Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 200,
                        // decoration: BoxDecoration(
                        //   borderRadius: BorderRadius.circular(10),
                        //   image: DecorationImage(
                        //     image: AssetImage(
                        //         "assets/turf_placeholder.jpg"), // Replace with real image URL
                        //     fit: BoxFit.cover,
                        //   ),
                        // ),
                      ),
                      SizedBox(height: 16),

                      // Turf Name
                      Text(
                        turf!["name"],
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),

                      // Turf Location & Category
                      Text("📍 Location: ${turf!["location"]}",
                          style: TextStyle(fontSize: 16)),
                      Text("⚽ Category: ${turf!["category"]}",
                          style: TextStyle(fontSize: 16)),
                      SizedBox(height: 8),

                      // Turf Price
                      Text(
                        "💰 Price per hour: \₹${turf!["price_per_hour"]}",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),
                      SizedBox(height: 16),

                      // Book Turf Button
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookTurfScreen(
                                  turfId: widget.trufId,
                                  turfPrice: turf!["price_per_hour"],
                                ),
                              ),
                            );
                            // print("Turf ID: ${turf!["id"]}");
                            // print("Turf Price: ${turf!["price_per_hour"]}");
                          },
                          child:
                              Text("Book Now", style: TextStyle(fontSize: 18)),
                          style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 50, vertical: 15)),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

Future<Map<String, dynamic>> fetchTurfDetails(int turfId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString("access_token");

  final response = await http.get(
    Uri.parse(turfDetailsUrl + "$turfId/"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Failed to load turf details");
  }
}
