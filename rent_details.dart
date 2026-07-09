import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:turf_booking1/const.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  String selectedRole = "user"; // Default role

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }


    Map<String, dynamic> userData = {
      "username": usernameController.text,
      "email": emailController.text,
      "password": passwordController.text,
      "phone_number": phoneController.text,
      "age": int.parse(ageController.text),
      "date_of_birth": dobController.text,
      "role": selectedRole
    };

    try {
      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(userData),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration successful!")),
        );
        Navigator.pop(context); // Go back to login screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${responseData['error']}")),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to connect to server")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      labelText: "Username",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    validator: (value) => value!.isEmpty ? "Enter username" : null,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => value!.contains("@") ? null : "Enter valid email",
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: "Password",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    obscureText: true,
                    validator: (value) => value!.length < 6 ? "Password too short" : null,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) => value!.length < 10 ? "Enter valid phone" : null,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: ageController,
                    decoration: InputDecoration(
                      labelText: "Age",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? "Enter age" : null,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 8.0), // Add margin
                  child: TextFormField(
                    controller: dobController,
                    decoration: InputDecoration(
                      labelText: "Date of Birth (YYYY-MM-DD)",
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0), // Add padding
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0), // Add border
                      ),
                    ),
                    readOnly: true,
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime(2000),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
                        });
                      }
                    },
                    validator: (value) => value!.isEmpty ? "Select Date of Birth" : null,
                  ),
                ),
                DropdownButtonFormField(
                  value: selectedRole,
                  items: [
                    DropdownMenuItem(child: Text("User"), value: "user"),
                    DropdownMenuItem(child: Text("Admin"), value: "admin"),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value.toString();
                    });
                  },
                  decoration: InputDecoration(labelText: "Role"),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: registerUser,
                  child: Text("Register"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
