import 'package:attendify/modules/admin_dashboard/admin_dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../controllers/app_controller.dart';
import '../../services/auth_service.dart';

class AdminDashboardView extends StatelessWidget {
  final AdminDashboardController adminController =
  Get.put(AdminDashboardController());

  final AppController appController = Get.find();

  AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => adminController.loadDashboardData(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Get.find<AuthService>().logout();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      body: Obx(() {
        if (adminController.isLoading.value &&
            adminController.allEmployees.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > 600;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilters(context, isTablet),
                  const SizedBox(height: 20),
                  _buildStatisticsCards(isTablet),
                  const SizedBox(height: 20),
                  const Text(
                    'Report',
                    style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildEmployeesList(),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  // =========================
  // 🔹 FILTERS
  // =========================

  Widget _buildFilters(BuildContext context, bool isTablet) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final isDaily =
              adminController.selectedReportType.value == "daily";

          return Column(
            children: [
              /// 🔹 ROW 1 → TODAY + TOGGLE
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.today, color: Colors.white),
                      label: const Text(
                        "Today",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white, // 🔥 FIX
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        await adminController.enableTodayMode();
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_view_day, size: 18),
                        Switch(
                          value: isDaily,
                          activeColor: Colors.blue,
                          onChanged: (value) async {
                            if (value) {
                              await adminController.setDailyMode();
                            } else {
                              await adminController.setMonthlyMode();
                            }
                          },
                        ),
                        const Icon(Icons.calendar_month, size: 18),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// 🔹 ROW 2 → DATE + SELECT
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd MMM yyyy').format(
                                adminController.selectedDate.value),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (isDaily) ...[
                    const SizedBox(width: 12),

                    /// 🔥 SELECT BUTTON FIXED
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit_calendar,
                          color: Colors.white),
                      label: const Text(
                        "Select",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white, // 🔥 FIX
                      ),
                      onPressed: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate:
                          adminController.selectedDate.value,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );

                        if (pickedDate != null) {
                          await adminController
                              .loadAttendanceByDate(pickedDate);
                        }
                      },
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              isTablet
                  ? Row(
                children: [
                  Expanded(child: _monthDropdown()),
                  const SizedBox(width: 12),
                  Expanded(child: _yearPicker(context)),
                ],
              )
                  : Column(
                children: [
                  _monthDropdown(),
                  const SizedBox(height: 12),
                  _yearPicker(context),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _monthDropdown() {
    return Obx(() => DropdownButtonFormField<int>(
      value: adminController.selectedMonth.value,
      decoration: const InputDecoration(
        labelText: "Month",
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 1, child: Text("January")),
        DropdownMenuItem(value: 2, child: Text("February")),
        DropdownMenuItem(value: 3, child: Text("March")),
        DropdownMenuItem(value: 4, child: Text("April")),
        DropdownMenuItem(value: 5, child: Text("May")),
        DropdownMenuItem(value: 6, child: Text("June")),
        DropdownMenuItem(value: 7, child: Text("July")),
        DropdownMenuItem(value: 8, child: Text("August")),
        DropdownMenuItem(value: 9, child: Text("September")),
        DropdownMenuItem(value: 10, child: Text("October")),
        DropdownMenuItem(value: 11, child: Text("November")),
        DropdownMenuItem(value: 12, child: Text("December")),
      ],
      onChanged: (value) async {
        if (value != null) {
          await adminController.changeMonth(value);
        }
      },
    ));
  }

  Widget _yearPicker(BuildContext context) {
    return Obx(() => InkWell(
      onTap: () => adminController.pickYear(context),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: "Year",
          border: OutlineInputBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(adminController.selectedYear.value.toString()),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    ));
  }

  Widget _buildStatisticsCards(bool isTablet) {
    return Obx(() => GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isTablet ? 3 : 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard("Total Employees",
            adminController.totalEmployees.value, Colors.blue),
        _buildStatCard(
            "Present", adminController.presentCount.value, Colors.green),
        _buildStatCard(
            "Late", adminController.lateCount.value, Colors.orange),
        _buildStatCard("Half Day",
            adminController.halfDayCount.value, Colors.amber),
        _buildStatCard("Not Checked In",
            adminController.notCheckedInCount.value, Colors.grey),
        _buildStatCard(
            "Absent", adminController.absentCount.value, Colors.red),
      ],
    ));
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return InkWell(
      onTap: () {
        adminController.openFilteredList(title);
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 4,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.9), color],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeesList() {
    return Obx(() => ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: adminController.allEmployees.length,
      itemBuilder: (context, index) {
        final employee = adminController.allEmployees[index];

        return Card(
          child: ListTile(
            leading: const Icon(Icons.person),
            title: Text(employee.name),
            subtitle: Text(employee.email),
          ),
        );
      },
    ));
  }
}