import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:turf_booking1/const.dart';
import 'package:turf_booking1/screens/booking.dart';
import 'package:turf_booking1/screens/create_event.dart';

class TurfDetailsScreen extends StatefulWidget {
  final int trufId;

  const TurfDetailsScreen({Key? key, required this.trufId}) : super(key: key);

  @override
  _TurfDetailsScreenState createState() => _TurfDetailsScreenState();
}

class _TurfDetailsScreenState extends State<TurfDetailsScreen> {
  Map<String, dynamic>? turf;
  bool isLoading = true;
  double weeklyPrice = 0.0;
  double monthlyPrice = 0.0;

  @override
  void initState() {
    super.initState();
    getrole();

    _razorpay = Razorpay();

    // Handle Payment Success, Failure, and External Wallet
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    fetchTurfDetails(widget.trufId);
  }

  String role = "";

  getrole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    role = prefs.getString("role")!;
    print(role);
  }

  Future<void> fetchTurfDetails(int turfId) async {
    try {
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
        setState(() {
          turf = jsonDecode(response.body);
          isLoading = false;

          // Calculate Weekly & Monthly Subscription Price
          double pricePerHour = double.parse(turf!["price_per_hour"]) ?? 0;
          weeklyPrice = pricePerHour * 7;
          monthlyPrice = pricePerHour * 30;
        });
      } else {
        throw Exception("Failed to load turf details");
      }
    } catch (e) {
      print("Error fetching turf details: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // Future<void> subscribe(String type, double amount) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? token = prefs.getString("access_token");
  //
  //   final response = await http.post(
  //     Uri.parse(createSubscriptionUrl),
  //     headers: {
  //       "Authorization": "Bearer $token",
  //       "Content-Type": "application/json",
  //     },
  //     body: jsonEncode({
  //       "turf_id": widget.trufId,
  //       "plan_type": type,
  //       "price": amount,
  //     }),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final responseData = jsonDecode(response.body);
  //     String orderId = responseData["order_id"];
  //     print("Proceeding to payment with Order ID: $orderId");
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Subscription failed")),
  //     );
  //   }
  // }

  Razorpay? _razorpay;

  // Initiate Subscription Payment
  Future<void> subscribe(String type, double amount) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    final response = await http.post(
      Uri.parse(createSubscriptionUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(
          {"turf_id": widget.trufId, "type": type, "amount": amount}),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      String orderId = responseData["order_id"];

      var options = {
        "key":
            "rzp_test_BZiFHRJqZLBsy2", // Replace with your actual Razorpay key
        "amount": (amount * 100).toInt(),
        "currency": "INR",
        "name": "Turf Subscription",
        "description": "$type Subscription for Turf",
        "order_id": orderId,
      };

      try {
        _razorpay?.open(options);
      } catch (e) {
        print("Error opening Razorpay: $e");
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Subscription failed")),
      );
    }
  }

  // Payment Success Callback
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print("Payment successful: ${response.paymentId}");

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    final responseStatus = await http.post(
      Uri.parse(confirmSubscriptionUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"razorpay_payment_id": response.paymentId}),
    );

    if (responseStatus.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Subscription successful!")),
      );
    }
  }

  // Payment Error Callback
  void _handlePaymentError(PaymentFailureResponse response) {
    print("Payment failed: ${response.message}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment failed, please try again.")),
    );
  }

  // External Wallet Callback
  void _handleExternalWallet(ExternalWalletResponse response) {
    print("External Wallet Selected: ${response.walletName}");
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Turf Details")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : turf == null
              ? Center(child: Text("Failed to load turf details"))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (turf!["image"] != null && turf!["image"].isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                              image:
                                  NetworkImage("$apiBaseUrl/${turf!["image"]}"),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                      SizedBox(height: 16),

                      // Turf Name
                      Text(
                        turf!["name"] ?? "Turf Name",
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 8),

                      // Turf Location & Category
                      Text(
                          "📍 Location: ${turf!["location"] ?? 'Not available'}",
                          style: TextStyle(fontSize: 16)),
                      Text(
                          "⚽ Category: ${turf!["category"] ?? 'Not available'}",
                          style: TextStyle(fontSize: 16)),

                      SizedBox(height: 8),

                      // Turf Price
                      Text(
                        "💰 Price per hour: ₹${turf!["price_per_hour"] ?? '0'}",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),

                      SizedBox(height: 16),

                      // Book Turf Button
                      role == "admin"
                          ? Center(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CreateEventScreen(
                                        turfId: widget.trufId,
                                      ),
                                    ),
                                  );
                                },
                                child: Text("Add event",
                                    style: TextStyle(fontSize: 18)),
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 50, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            )
                          : Center(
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
                                },
                                child: Text("Book Now",
                                    style: TextStyle(fontSize: 18)),
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 50, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),

                      SizedBox(height: 16),

                      // Subscription Buttons
                      role == "admin"
                          ? Container()
                          : Column(
                              children: [
                                Text("📅 Subscription Options",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () =>
                                          subscribe("Weekly", weeklyPrice),
                                      child: Text(
                                          "Weekly - ₹${weeklyPrice.toStringAsFixed(2)}"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blueAccent,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          subscribe("Monthly", monthlyPrice),
                                      child: Text(
                                          "Monthly - ₹${monthlyPrice.toStringAsFixed(2)}"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Colors.deepOrangeAccent,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }
}
