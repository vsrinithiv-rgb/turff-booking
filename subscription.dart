import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf_booking1/const.dart';

class RentingDetailsScreen extends StatefulWidget {
  final int productId;
  final int quantity;
  final double pricePerHour;

  RentingDetailsScreen(
      {required this.productId,
      required this.quantity,
      required this.pricePerHour});

  @override
  _RentingDetailsScreenState createState() => _RentingDetailsScreenState();
}

class _RentingDetailsScreenState extends State<RentingDetailsScreen> {
  Razorpay _razorpay = Razorpay();
  DateTime? _startTime;
  DateTime? _endTime;
  double _totalPrice = 0.0;
  double _pricePerHour = 0.0;
  int _rentOrderId = 0;

  @override
  void initState() {
    super.initState();
    _pricePerHour = widget.pricePerHour;
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
  }

  void calculateTotalPrice() {
    if (_startTime != null && _endTime != null) {
      double hours = _endTime!.difference(_startTime!).inHours.toDouble();
      setState(() {
        _totalPrice = widget.quantity * _pricePerHour * hours;
      });
    }
  }

  Future<void> createRentingOrder() async {
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select start and end time")),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");
    final response = await http.post(
      Uri.parse(createRentingOrderUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "product_id": widget.productId,
        "quantity": widget.quantity,
        "start_time": _startTime.toString(),
        "end_time": _endTime.toString(),
      }),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      _rentOrderId = data["rent_order_id"];
      startRazorpayPayment(data["order_id"], data["amount"]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to create renting order")),
      );
    }
  }

  void startRazorpayPayment(String orderId, double amount) {
    var options = {
      "key": "rzp_test_BZiFHRJqZLBsy2",
      'currency': 'INR',
      'name': 'Rent Equipment',
      'order_id': orderId,
      'description': 'Rental payment',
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
        "rent_order_id": _rentOrderId,
        "payment_id": response.paymentId,
      }),
    );

    if (confirmResponse.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Renting confirmed successfully!")),
      );
      Navigator.pop(context);
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment failed")),
    );
  }

  Future<void> _selectDateTime(BuildContext context, bool isStart) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );

    if (picked != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        DateTime finalDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        setState(() {
          if (isStart) {
            _startTime = finalDateTime;
          } else {
            _endTime = finalDateTime;
          }
          calculateTotalPrice();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Rent Details")),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Start Time:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ElevatedButton(
              onPressed: () => _selectDateTime(context, true),
              child: Text(_startTime != null
                  ? _startTime.toString()
                  : "Select Start Time"),
            ),
            SizedBox(height: 15),
            Text("End Time:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ElevatedButton(
              onPressed: () => _selectDateTime(context, false),
              child: Text(
                  _endTime != null ? _endTime.toString() : "Select End Time"),
            ),
            SizedBox(height: 15),
            Text("Total Price: ₹$_totalPrice",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),
            ElevatedButton(
              onPressed: createRentingOrder,
              child: Text("Proceed to Payment"),
            ),
          ],
        ),
      ),
    );
  }
}
