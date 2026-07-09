import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:turf_booking1/const.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _profile = {};
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token"); // Get JWT token

    final response = await http.get(
      Uri.parse(profileUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        _profile = jsonDecode(response.body);
        _nameController.text = _profile["name"];
        _phoneController.text = _profile["phone"];
        _ageController.text = _profile["age"].toString();
        _dobController.text = _profile["dob"];
        _isLoading = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile")),
      );
    }
  }

  Future<void> updateProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token"); // Get JWT token

    final response = await http.put(
      Uri.parse(profileUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "name": _nameController.text,
        "phone": _phoneController.text,
        "age": _ageController.text,
        "dob": _dobController.text,
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Profile updated successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Profile")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: "Name"),
                  ),
                  ListTile(
                    title: Text("Email",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(_profile["email"] ?? ""),
                  ),
                  ListTile(
                    title: Text("Role",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(_profile["role"] ?? ""),
                  ),
                  TextField(
                    controller: _phoneController,
                    decoration: InputDecoration(labelText: "Phone Number"),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: _ageController,
                    decoration: InputDecoration(labelText: "Age"),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: _dobController,
                    decoration: InputDecoration(
                        labelText: "Date of Birth (YYYY-MM-DD)"),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: updateProfile,
                    child: Text("Update Profile"),
                  ),
                ],
              ),
            ),
    );
  }
}
