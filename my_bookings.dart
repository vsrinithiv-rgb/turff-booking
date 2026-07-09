import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:turf_booking1/const.dart';
import 'package:turf_booking1/screens/reset_password.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> sendOtp() async {
    setState(() => _isLoading = true);
    final response = await http.post(
      Uri.parse(forgotPasswordUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": _emailController.text}),
    );

    setState(() => _isLoading = false);
    if (response.statusCode == 200) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                ResetPasswordScreen(email: _emailController.text)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${jsonDecode(response.body)["error"]}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Forgot Password")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Enter your registered email to receive OTP",
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 10),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            _isLoading
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: sendOtp,
              child: Text("Send OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
