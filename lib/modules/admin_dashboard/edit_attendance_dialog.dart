// lib/views/admin/edit_attendance_dialog.dart
import 'package:flutter/material.dart';
import '../../data/models/attendance_model.dart';

class EditAttendanceDialog extends StatefulWidget {
  final AttendanceModel attendance;
  final Function(AttendanceModel) onSave;

  const EditAttendanceDialog({
    super.key,
    required this.attendance,
    required this.onSave,
  });

  @override
  State<EditAttendanceDialog> createState() => _EditAttendanceDialogState();
}

class _EditAttendanceDialogState extends State<EditAttendanceDialog> {
  late DateTime? checkInTime;
  late DateTime? checkOutTime;
  late String status;
  late bool isOutsideCheckout;

  final List<String> statusOptions = ['present', 'late', 'half_day', 'absent'];

  @override
  void initState() {
    super.initState();
    checkInTime = widget.attendance.checkInTime;
    checkOutTime = widget.attendance.checkOutTime;
    status = widget.attendance.status;
    isOutsideCheckout = widget.attendance.isOutsideCheckout;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Attendance'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Check In Time
            ListTile(
              title: const Text('Check In Time'),
              subtitle: Text(checkInTime != null
                  ? _formatDateTime(checkInTime!)
                  : 'Not checked in'),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _selectDateTime(true),
              ),
            ),

            // Check Out Time
            ListTile(
              title: const Text('Check Out Time'),
              subtitle: Text(checkOutTime != null
                  ? _formatDateTime(checkOutTime!)
                  : 'Not checked out'),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _selectDateTime(false),
              ),
            ),

            // Status Dropdown
            DropdownButtonFormField<String>(
              value: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: statusOptions.map((String option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(option.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  status = value!;
                });
              },
            ),

            // Outside Checkout Checkbox
            CheckboxListTile(
              title: const Text('Outside Checkout'),
              value: isOutsideCheckout,
              onChanged: (value) {
                setState(() {
                  isOutsideCheckout = value!;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final updatedAttendance = AttendanceModel(
              id: widget.attendance.id,
              userId: widget.attendance.userId,
              date: widget.attendance.date,
              checkInTime: checkInTime,
              checkOutTime: checkOutTime,
              status: status,
              checkInLatitude: widget.attendance.checkInLatitude,
              checkInLongitude: widget.attendance.checkInLongitude,
              checkOutLatitude: widget.attendance.checkOutLatitude,
              checkOutLongitude: widget.attendance.checkOutLongitude,
              isOutsideCheckout: isOutsideCheckout,
              createdAt: widget.attendance.createdAt,
              updatedAt: DateTime.now(),
            );
            widget.onSave(updatedAttendance);
            Navigator.pop(context);
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }

  Future<void> _selectDateTime(bool isCheckIn) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: checkInTime ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(checkInTime ?? DateTime.now()),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        setState(() {
          if (isCheckIn) {
            checkInTime = newDateTime;
          } else {
            checkOutTime = newDateTime;
          }
        });
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}