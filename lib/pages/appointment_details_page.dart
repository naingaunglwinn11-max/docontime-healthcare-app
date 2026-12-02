import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider for notification handling
import 'notification_provider.dart'; // Import the notification provider class
import 'notification_model.dart'; // Import the notification model

// Appointment Details Page Widget
class AppointmentDetailsPage extends StatefulWidget {
  final String patientName;
  final String appointmentDate;
  final String appointmentTime;
  final String purpose;
  final String appointmentId;
  final int patientAge;
  final String patientEmail;
  final String patientPhone;
  final String serviceType;
  final double totalAmount;
  final String discount;

  const AppointmentDetailsPage({
    super.key,
    required this.patientName,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.purpose,
    required this.appointmentId,
    required this.patientAge,
    required this.patientEmail,
    required this.patientPhone,
    required this.serviceType,
    required this.totalAmount,
    required this.discount,
  });

  @override
  _AppointmentDetailsPageState createState() => _AppointmentDetailsPageState();
}

class _AppointmentDetailsPageState extends State<AppointmentDetailsPage> {
  bool isEditing = false; // Toggle to enable/disable editing

  // Text controllers for editing fields
  late TextEditingController patientNameController;
  late TextEditingController appointmentDateController;
  late TextEditingController appointmentTimeController;
  late TextEditingController purposeController;
  late TextEditingController patientAgeController;
  late TextEditingController patientEmailController;
  late TextEditingController patientPhoneController;
  late TextEditingController serviceTypeController;
  late TextEditingController totalAmountController;
  late TextEditingController discountController;

  @override
  void initState() {
    super.initState();
    // Initialize text controllers with widget data
    patientNameController = TextEditingController(text: widget.patientName);
    appointmentDateController = TextEditingController(text: widget.appointmentDate);
    appointmentTimeController = TextEditingController(text: widget.appointmentTime);
    purposeController = TextEditingController(text: widget.purpose);
    patientAgeController = TextEditingController(text: widget.patientAge.toString());
    patientEmailController = TextEditingController(text: widget.patientEmail);
    patientPhoneController = TextEditingController(text: widget.patientPhone);
    serviceTypeController = TextEditingController(text: widget.serviceType);
    totalAmountController = TextEditingController(text: widget.totalAmount.toStringAsFixed(2));
    discountController = TextEditingController(text: widget.discount);
  }

  // Function to delete an appointment
  Future<void> _deleteAppointment() async {
    try {
      final appointmentRef = FirebaseFirestore.instance.collection('appointments').doc(widget.appointmentId);
      await appointmentRef.delete();

      // Notify user and send notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment deleted successfully!')),
      );

      Provider.of<NotificationProvider>(context, listen: false).addNotification(
        NotificationModel(
          title: 'Appointment Deleted',
          message: 'Appointment for ${widget.patientName} has been deleted.',
          timestamp: DateTime.now(),
        ),
      );

      // Navigate back after deletion
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting appointment: $e')),
      );
    }
  }

  // Function to save appointment details
  Future<void> _saveAppointmentDetails() async {
    try {
      final appointmentRef = FirebaseFirestore.instance.collection('appointments').doc(widget.appointmentId);

      await appointmentRef.update({
        'patientName': patientNameController.text,
        'appointmentDate': appointmentDateController.text,
        'appointmentTime': appointmentTimeController.text,
        'purpose': purposeController.text,
        'patientAge': int.parse(patientAgeController.text),
        'patientEmail': patientEmailController.text,
        'patientPhone': patientPhoneController.text,
        'serviceType': serviceTypeController.text,
        'totalAmount': double.parse(totalAmountController.text),
        'discount': discountController.text,
      });

      // Notify user and send notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment details saved successfully!')),
      );

      Provider.of<NotificationProvider>(context, listen: false).addNotification(
        NotificationModel(
          title: 'Appointment Updated',
          message: 'Appointment for ${widget.patientName} has been updated.',
          timestamp: DateTime.now(),
        ),
      );

      // Exit editing mode
      setState(() {
        isEditing = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving appointment details: $e')),
      );
    }
  }

  // Function to select date using a date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(appointmentDateController.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        appointmentDateController.text = pickedDate.toIso8601String().split('T')[0];
      });
    }
  }

  // Function to select time using a time picker
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        appointmentTimeController.text = pickedTime.format(context);
      });
    }
  }

  // Build method for the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        elevation: 5,
        title: const Text(
          'Appointment Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.save : Icons.edit),
            tooltip: isEditing ? 'Save' : 'Edit',
            color: Colors.white,
            onPressed: () {
              setState(() {
                if (isEditing) {
                  _saveAppointmentDetails();
                }
                isEditing = !isEditing;
              });
            },
          ),
          if (!isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Delete',
              color: Colors.white,
              onPressed: _deleteAppointment,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildCard('Patient Info', [
                _buildEditableField('Patient Name', patientNameController, Icons.person),
                _buildEditableField('Age', patientAgeController, Icons.cake),
                _buildEditableField('Email', patientEmailController, Icons.email),
                _buildEditableField('Phone', patientPhoneController, Icons.phone),
              ]),
              _buildCard('Appointment Details', [
                _buildEditableField('Date', appointmentDateController, Icons.calendar_today, isDate: true),
                _buildEditableField('Time', appointmentTimeController, Icons.access_time, isTime: true),
                _buildEditableField('Purpose', purposeController, Icons.description),
                _buildEditableField('Service Type', serviceTypeController, Icons.medical_services),
              ]),
              _buildCard('Payment Details', [
                _buildEditableField('Total Amount', totalAmountController, Icons.monetization_on),
                _buildEditableField('Discount', discountController, Icons.discount),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  // Helper function to build a card section
  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[800]),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  // Helper function to build editable or read-only fields
  Widget _buildEditableField(String label, TextEditingController controller, IconData icon, {bool isDate = false, bool isTime = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[800], size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.blue[800]),
                ),
                const SizedBox(height: 6),
                isEditing
                    ? isDate
                    ? GestureDetector(
                  onTap: () => _selectDate(context),
                  child: TextField(
                    controller: controller,
                    enabled: false,
                    decoration: InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today, color: Colors.blue[800]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                  ),
                )
                    : isTime
                    ? GestureDetector(
                  onTap: () => _selectTime(context),
                  child: TextField(
                    controller: controller,
                    enabled: false,
                    decoration: InputDecoration(
                      suffixIcon: Icon(Icons.access_time, color: Colors.blue[800]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                  ),
                )
                    : TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  ),
                )
                    : Text(
                  controller.text,
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
