import 'package:flutter/material.dart';
import 'auth_page_base.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/map_picker_controller.dart';

class RegisterPageBase extends StatefulWidget {
  final String title;
  final List<String> fields;

  const RegisterPageBase({
    super.key,
    required this.title,
    required this.fields,
  });

  @override
  State<RegisterPageBase> createState() => _RegisterPageBaseState();
}

class _RegisterPageBaseState extends State<RegisterPageBase> {
  final Map<String, TextEditingController> _controllers = {};
  bool _isLoading = false;
  GeoPoint? _selectedLocation;

  @override
  void initState() {
    super.initState();
    for (var field in widget.fields) {
      _controllers[field] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() => _isLoading = true);
    try {
      final data = _controllers.map((key, value) => MapEntry(key, value.text.trim()));
      
      for (var field in widget.fields) {
        if (!field.contains('(Optional)') && data[field]!.isEmpty) {
          throw Exception("$field is required");
        }
      }

      String collection = '';
      if (widget.title.contains('NGO')) {
        collection = 'ngos';
        if (_selectedLocation == null) {
          throw Exception("Please select NGO location on the map.");
        }
      } else if (widget.title.contains('Contributor')) {
        collection = 'contributors';
      } else {
        collection = 'service_seekers';
      }

      Map<String, dynamic> firestoreData = {
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'userType': collection == 'ngos' ? 'ngo' : (collection == 'contributors' ? 'contributor' : 'seeker'),
      };

      if (collection == 'ngos') {
        firestoreData.addAll({
          'name': data['NGO Name'],
          'username': data['Username'],
          'password': data['Password'],
          'aim': data['Aim'],
          'description': data['Description'],
          'establishmentYear': int.tryParse(data['Establishment Year'] ?? '') ?? 0,
          'address': data['Address (Optional)'],
          'email': data['Email (Optional)'],
          'mobileno': data['Mobile Number (Optional)'],
          'services': data['Services (Comma separated)']?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [],
          'location': _selectedLocation,
        });
      } else if (collection == 'contributors') {
        firestoreData.addAll({
          'fullName': data['Full Name'],
          'username': data['Username'],
          'password': data['Password'],
          'gender': data['Gender'],
          'dateOfBirth': Timestamp.fromDate(DateTime.tryParse(data['Date of Birth (YYYY-MM-DD)'] ?? '') ?? DateTime.now()),
          'city': data['City (Optional)'],
          'state': data['State (Optional)'],
          'email': data['Email (Optional)'],
          'phone': data['Mobile Number (Optional)'],
          'education': data['Education'],
          'knownSkills': data['Skills (Comma separated)']?.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [],
        });
      } else {
        firestoreData.addAll({
          'fullName': data['Full Name'],
          'username': data['Username'],
          'password': data['Password'],
          'gender': data['Gender'],
          'dateOfBirth': Timestamp.fromDate(DateTime.tryParse(data['Date of Birth (YYYY-MM-DD)'] ?? '') ?? DateTime.now()),
          'address': data['Address (Optional)'],
          'email': data['Email (Optional)'],
          'mobileno': data['Mobile Number (Optional)'],
        });
      }

      await FirebaseFirestore.instance.collection(collection).add(firestoreData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration Successful! Please login.'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isNgo = widget.title.contains('NGO');

    return AuthPageBase(
      title: widget.title,
      subtitle: 'Create your account',
      formContent: SingleChildScrollView(
        child: Column(
          children: [
            for (final field in widget.fields) ...[
              if (isNgo && field == 'Address (Optional)') ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      MapPickerController.openMapPicker(context, (latLng, address) {
                        setState(() {
                          _selectedLocation = GeoPoint(latLng.latitude, latLng.longitude);
                          _controllers[field]!.text = address;
                        });
                      });
                    },
                    icon: const Icon(Icons.map, color: Colors.green),
                    label: Text(_selectedLocation == null ? "Select Location on Map" : "Location Selected ✓"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: Colors.green),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _controllers[field],
                obscureText: field.toLowerCase().contains('password'),
                decoration: InputDecoration(
                  labelText: field,
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Register',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
