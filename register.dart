import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';

class MyRentingScreen extends StatefulWidget {
  @override
  _MyRentingScreenState createState() => _MyRentingScreenState();
}

class _MyRentingScreenState extends State<MyRentingScreen> {
  List<dynamic> _rentingOrders = [];

  @override
  void initState() {
    super.initState();
    fetchMyRentingOrders();
  }

  Future<void> fetchMyRentingOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _accessToken = prefs.getString("access_token");
    final response = await http.get(
      Uri.parse(myRentingOrdersUrl),
      headers: {"Authorization": "Bearer $_accessToken"},
    );

    if (response.statusCode == 200) {
      setState(() {
        _rentingOrders = jsonDecode(response.body)["orders"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load renting orders")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Renting Orders")),
      body: _rentingOrders.isEmpty
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _rentingOrders.length,
              itemBuilder: (context, index) {
                var order = _rentingOrders[index];
                var product = order["product"];

                return Card(
                  margin: EdgeInsets.all(8),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              "$apiBaseUrl/${order["image"]}",
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.fitHeight,
                            )),
                        SizedBox(height: 10),

                        Text(
                          product["name"],
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 5),

                        Text("Start Time: ${order["start_time"]}"),
                        Text("End Time: ${order["end_time"]}"),
                        Text("Quantity: ${order["quantity"]}"),
                        Text("Total Cost: ₹${order["total_price"]}"),

                        Text(
                          "Status: ${order["status"]}",
                          style: TextStyle(
                            color: order["status"] == "Active"
                                ? Colors.green
                                : Colors.red,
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
