import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/attendance_model.dart';
import '../../data/models/user_model.dart';

class ReportDetailView extends StatelessWidget {
  final List<AttendanceModel> list;
  final String title;
  final List<UserModel> allEmployees;

  const ReportDetailView({
    super.key,
    required this.list,
    required this.title,
    required this.allEmployees,
  });

  String getEmployeeName(String userId) {
    final user = allEmployees.firstWhereOrNull((e) => e.id == userId);
    return user?.name ?? "Unknown";
  }

  String getEmployeeEmail(String userId) {
    final user = allEmployees.firstWhereOrNull((e) => e.id == userId);
    return user?.email ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue,
      ),
      body: list.isEmpty
          ? const Center(child: Text("No Data Found"))
          : ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];

          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(getEmployeeName(item.userId)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(getEmployeeEmail(item.userId)),
                  const SizedBox(height: 4),
                  Text("Status: ${item.status}"),
                  if (item.checkInTime != null)
                    Text("Check-in: ${item.checkInTime}"),
                  if (item.checkOutTime != null)
                    Text("Check-out: ${item.checkOutTime}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}