import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';
import 'package:turf_booking1/screens/rent_details.dart';

class RentingScreen extends StatefulWidget {
  @override
  _RentingScreenState createState() => _RentingScreenState();
}

class _RentingScreenState extends State<RentingScreen> {
  Razorpay _razorpay = Razorpay();
  List<dynamic> _products = [];
  int? _selectedProduct;
  int _quantity = 1;
  DateTime? _startTime, _endTime;

  @override
  void initState() {
    super.initState();
    fetchRentingProducts();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
  }

  Future<void> fetchRentingProducts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");
    final response = await http.get(
      Uri.parse(rentalProductUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        _products = jsonDecode(response.body)["products"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load products")),
      );
    }
  }

  Future<void> createRentingOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    if (_selectedProduct == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select product, time & quantity")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse(createRentingOrderUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "product_id": _selectedProduct,
        "quantity": _quantity,
        "start_time": _startTime.toString(),
        "end_time": _endTime.toString(),
      }),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      startRazorpayPayment(
          data["order_id"], data["amount"], data["rent_order_id"]);
    }
  }

  void startRazorpayPayment(String orderId, double amount, int rentOrderId) {
    var options = {
      'key': 'your_razorpay_key',
      'amount': (amount * 100).toInt(),
      'currency': 'INR',
      'name': 'Rent Playing Material',
      'order_id': orderId,
      'description': 'Renting payment',
    };

    _razorpay.open(options);
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");
    final confirmResponse = await http.post(
      Uri.parse(confirmRentingPaymentUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "rent_order_id": _selectedProduct,
        "payment_id": response.paymentId,
      }),
    );

    if (confirmResponse.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Renting confirmed")),
      );
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment failed")),
    );
  }

  void rentProduct(int productId, int quantity, double pricePerHour) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => RentingDetailsScreen(
                productId: productId,
                quantity: quantity,
                pricePerHour: pricePerHour)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Rent Equipment")),
      body: _products.isEmpty
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (context, index) {
                var product = _products[index];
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
                        // ✅ Product Image with Fallback
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: product["image"] != null &&
                                  product["image"].isNotEmpty
                              ? Image.network(
                                  "$apiBaseUrl/media/${product["image"]}",
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.fitHeight,
                                )
                              : Image.asset(
                                  "assets/images/default_product.jpg",
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        SizedBox(height: 10),

                        Text(
                          product["name"],
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 5),

                        Text(product["description"]),
                        SizedBox(height: 5),

                        Text("Price per Hour: ₹${product["price_per_hour"]}"),
                        SizedBox(height: 5),
                        Text("Available: ${product["stock"]}"),
                        SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DropdownButton<int>(
                              value: product["selected_quantity"] ?? 1,
                              items: List.generate(
                                product["stock"],
                                (i) => DropdownMenuItem(
                                    value: i + 1, child: Text("${i + 1}")),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  product["selected_quantity"] = value!;
                                });
                              },
                            ),
                            ElevatedButton(
                              onPressed: product["stock"] > 0
                                  ? () => rentProduct(
                                      product["id"],
                                      product["selected_quantity"] ?? 1,
                                      double.parse(product["price_per_hour"]))
                                  : null,
                              child: Text("Rent Now"),
                            ),
                          ],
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
