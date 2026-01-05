import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/map_picker_controller.dart';

bool isTimeValid(TimeOfDay s, TimeOfDay e, TimeOfDay open, TimeOfDay close) {
  double start = s.hour + s.minute / 60.0;
  double end = e.hour + e.minute / 60.0;
  double opening = open.hour + open.minute / 60.0;
  double closing = close.hour + close.minute / 60.0;
  return start >= opening && end <= closing && start < end;
}

void showApplicationSheet(BuildContext context, String ngoId, String ngoName, {
  required bool isNeedful,
  Map<String, dynamic>? volunteerAvailability,
  Map<String, dynamic>? employeeWorkingHours,
}) {
  String applicationType = isNeedful ? 'service' : 'volunteer';
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  GeoPoint? seekerLocation;
  String? seekerAddress;
  final TextEditingController descriptionController = TextEditingController();

  TimeOfDay ngoOpen = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay ngoClose = const TimeOfDay(hour: 18, minute: 0);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 20, right: 20, top: 15,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  Text(isNeedful ? "Request Assistance from $ngoName" : "Apply to Join $ngoName",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 20),

                  if (!isNeedful) ...[
                    const Text("Preferred Role", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text("Volunteer")),
                            selected: applicationType == 'volunteer',
                            onSelected: (val) { if (val) setSheetState(() => applicationType = 'volunteer'); },
                            selectedColor: Colors.green.withValues(alpha: 0.2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text("Employee")),
                            selected: applicationType == 'employee',
                            onSelected: (val) { if (val) setSheetState(() => applicationType = 'employee'); },
                            selectedColor: Colors.green.withValues(alpha: 0.2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  const Text("Select Date (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (d != null) setSheetState(() => selectedDate = d);
                    },
                    icon: const Icon(Icons.calendar_today_rounded, size: 18, color: Colors.green),
                    label: Text(selectedDate == null
                        ? "Choose a Date"
                        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        style: const TextStyle(color: Colors.black87)),
                  ),
                  const SizedBox(height: 20),

                  const Text("Select Preferred Time (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("NGO Active Hours: ${ngoOpen.format(context)} - ${ngoClose.format(context)}",
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await showTimePicker(context: context, initialTime: ngoOpen);
                            if (t != null) setSheetState(() => startTime = t);
                          },
                          child: Text(startTime?.format(context) ?? "Start Time", style: const TextStyle(color: Colors.black87)),
                        ),
                      ),
                      const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text("to")),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await showTimePicker(context: context, initialTime: ngoClose);
                            if (t != null) setSheetState(() => endTime = t);
                          },
                          child: Text(endTime?.format(context) ?? "End Time", style: const TextStyle(color: Colors.black87)),
                        ),
                      ),
                    ],
                  ),

                  if (isNeedful) ...[
                    const SizedBox(height: 20),
                    const Text("Where do you need the service? (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
                    const Text("Select only if you need the NGO to come to your locality", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        MapPickerController.openMapPicker(context, (latLng, address) {
                          setSheetState(() {
                            seekerLocation = GeoPoint(latLng.latitude, latLng.longitude);
                            seekerAddress = address;
                          });
                        });
                      },
                      icon: const Icon(Icons.my_location_rounded, size: 18, color: Colors.green),
                      label: Text(seekerLocation == null ? "Select Locality on Map" : "Location Selected ✓"),
                    ),
                    if (seekerAddress != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text("At: $seekerAddress", style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                      ),
                  ],

                  const SizedBox(height: 20),
                  Text(isNeedful ? "Describe your Requirement" : "Tell us about yourself", 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: isNeedful 
                        ? "Please provide details about the help you are seeking..." 
                        : "Please share a brief introduction and why you'd like to join us.",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),

                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (descriptionController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Please provide a description or introduction."))
                          );
                          return;
                        }

                        if (startTime != null && endTime != null) {
                           if (!isTimeValid(startTime!, endTime!, ngoOpen, ngoClose)) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(
                                 content: Text("Selected slot is outside NGO's operating hours."),
                                 backgroundColor: Colors.redAccent,
                               ),
                             );
                             return;
                           }
                        }

                        try {
                          final prefs = await SharedPreferences.getInstance();
                          final String? userId = prefs.getString('userId');
                          final String? userName = prefs.getString('userName');
                          final String? userType = prefs.getString('userType');

                          if (userId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Session expired. Please sign in again.")));
                            return;
                          }

                          String collection = userType == 'contributor' ? 'contributors' : 'service_seekers';
                          final userDoc = await FirebaseFirestore.instance.collection(collection).doc(userId).get();
                          final userData = userDoc.data() ?? {};

                          int age = 0;
                          if (userData['dateOfBirth'] != null) {
                            DateTime dob = (userData['dateOfBirth'] as Timestamp).toDate();
                            age = DateTime.now().year - dob.year;
                          }

                          final ngoDoc = await FirebaseFirestore.instance.collection('ngos').doc(ngoId).get();
                          final ngoData = ngoDoc.data() ?? {};

                          Map<String, dynamic> applicationData = {
                            'ngoId': ngoId,
                            'ngoName': ngoName,
                            'ngoAim': ngoData['aim'] ?? "",
                            'ngoAddress': ngoData['address'] ?? "",
                            'applicantId': userId,
                            'applicantName': userName ?? userData['fullName'] ?? userData['name'] ?? "Anonymous",
                            'applicantType': userType,
                            'applicationType': applicationType,
                            'status': 'pending',
                            'description': descriptionController.text.trim(),
                            'createdAt': FieldValue.serverTimestamp(),
                            'applicantAge': age,
                            'applicantEmail': userData['email'] ?? "N/A",
                            'applicantPhone': userData['phone'] ?? userData['mobileno'] ?? "N/A",
                            'applicantAddress': userData['address'] ?? userData['city'] ?? "N/A",
                            'applicantGender': userData['gender'] ?? "N/A",
                          };

                          if (selectedDate != null) applicationData['date'] = selectedDate;
                          if (startTime != null) applicationData['startTime'] = startTime!.format(context);
                          if (endTime != null) applicationData['endTime'] = endTime!.format(context);
                          
                          if (seekerLocation != null) {
                            applicationData['seekerRequestedLocation'] = seekerLocation;
                            applicationData['seekerRequestedAddress'] = seekerAddress;
                          }

                          if (userType == 'contributor') {
                            applicationData['applicantEducation'] = userData['education'] ?? "N/A";
                            applicationData['applicantSkills'] = userData['knownSkills'] ?? [];
                          }

                          await FirebaseFirestore.instance.collection('applications').add(applicationData);

                          if (context.mounted) {
                             Navigator.pop(context);
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text("Application submitted successfully!"), backgroundColor: Colors.green),
                             );
                          }
                        } catch (e) {
                           if (context.mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                             );
                           }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      child: const Text("Submit Application"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
