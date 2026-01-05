import 'package:flutter/material.dart';

class ActivityRecord {
  final String ngoName;
  final String type;
  final String status;
  final String timeSlot;
  final DateTime scheduledDate;
  final DateTime appliedAt;

  ActivityRecord({
    required this.ngoName,
    required this.type,
    required this.status,
    required this.timeSlot,
    required this.scheduledDate,
    required this.appliedAt,
  });
}

class UserActivityController {
  static final List<ActivityRecord> myActivities = [];

  static void addActivity({
    required String ngoName,
    required String type,
    required String slot,
    required DateTime date,
  }) {
    myActivities.add(
      ActivityRecord(
        ngoName: ngoName,
        type: type,
        status: 'Pending',
        timeSlot: slot,
        scheduledDate: date,
        appliedAt: DateTime.now(),
      ),
    );
  }
}