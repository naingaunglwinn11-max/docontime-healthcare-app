import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:provider/provider.dart'; // Import provider package
import 'dash_board_page.dart';
import 'notification_provider.dart'; // Import your NotificationProvider
import 'notification_model.dart';

class AppointmentCreationPage extends StatefulWidget {
  const AppointmentCreationPage({super.key});

  @override
  _AppointmentCreationPageState createState() =>
      _AppointmentCreationPageState();
}

class _AppointmentCreationPageState extends State<AppointmentCreationPage> {
  // Controllers for form fields
  final TextEditingController _patientNameController = TextEditingController();
  final TextEditingController _patientAgeController = TextEditingController();
  final TextEditingController _patientEmailController = TextEditingController();
  final TextEditingController _patientPhoneController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _additionalNotesController = TextEditingController();
  final TextEditingController _additionalFeesController = TextEditingController();

  // Appointment details
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedService;
  String? _selectedDiscount;
  double totalAmount = 0.0;

  /// Calculate the total charges based on service type, additional fees, and discount.
  void calculateCharges() {
    double serviceFee = 0.0;

    switch (_selectedService) {
      case 'Consultation':
        serviceFee = 200.0;
        break;
      case 'Surgery':
        serviceFee = 1000.0;
        break;
      case 'Therapy':
        serviceFee = 250.0;
        break;
      default:
        serviceFee = 0.0;
    }

    double additionalFees = double.tryParse(_additionalFeesController.text) ?? 0;
    double discount = _selectedDiscount == '10% Discount'
        ? 0.1
        : (_selectedDiscount == '20% Discount' ? 0.2 : 0.0);

    setState(() {
      totalAmount = (serviceFee + additionalFees) * (1 - discount);
    });
  }

  /// Show a date picker and set the selected date.
  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  /// Show a time picker and set the selected time.
  Future<void> _selectTime() async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  /// Save the appointment details to Firestore.
  Future<void> _saveAppointment() async {
    if (_patientNameController.text.isEmpty ||
        _selectedDate == null ||
        _selectedTime == null ||
        _selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    try {
      // Get the currently logged-in user
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in first')),
        );
        return;
      }

      String userId = user.uid;
      String patientID = FirebaseFirestore.instance.collection('appointments').doc().id;
      String invoiceID = FirebaseFirestore.instance.collection('appointments').doc().id;

      // Add appointment data to Firestore
      DocumentReference appointmentRef = await FirebaseFirestore.instance
          .collection('appointments')
          .add({
        'invoiceID': invoiceID,
        'patientID': patientID,
        'patientName': _patientNameController.text,
        'patientAge': _patientAgeController.text,
        'patientEmail': _patientEmailController.text,
        'patientPhone': _patientPhoneController.text,
        'appointmentDate': _selectedDate!.toIso8601String(),
        'appointmentTime': _selectedTime!.format(context),
        'serviceType': _selectedService,
        'additionalFees': double.tryParse(_additionalFeesController.text) ?? 0,
        'discount': _selectedDiscount ?? 'None',
        'totalAmount': totalAmount,
        'purpose': _purposeController.text,
        'additionalNotes': _additionalNotesController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'uid': userId,
      });

      // Update the appointment document with the appointmentId
      await appointmentRef.update({'appointmentId': appointmentRef.id});

      // Save patient data to Firestore
      DocumentReference patientRef = FirebaseFirestore.instance
          .collection('patients')
          .doc(patientID);

      await patientRef.set({
        'patientID': patientID,
        'patientName': _patientNameController.text,
        'patientAge': _patientAgeController.text,
        'patientEmail': _patientEmailController.text,
        'patientPhone': _patientPhoneController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'appointmentId': appointmentRef.id,
        'uid': userId,
      }, SetOptions(merge: true));

      // Add a notification
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
      notificationProvider.addNotification(
        NotificationModel(
          title: 'Appointment Scheduled',
          message: 'A new appointment has been scheduled for ${_patientNameController.text}.',
          timestamp: DateTime.now(),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment saved successfully!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardPage(uid: userId),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving appointment: $e')),
      );
    }
  }

  /// Build a section header with an icon.
  Widget buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[800]),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Build an input field with a controller.
  Widget buildInputField(TextEditingController controller, String hintText,
      {Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        onChanged: onChanged,
      ),
    );
  }

  /// Build a dropdown with a list of items.
  Widget buildDropdown(List<String> items, String hintText, String? value,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blue),
        ),
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(hintText),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          isDense: true,
          underline: const SizedBox(),
        ),
      ),
    );
  }

  /// Build the date and time picker row.
  Widget buildDateTimePickerRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildSectionHeader('Appointment Date', Icons.event),
              ElevatedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.event),
                label: Text(
                  _selectedDate == null
                      ? 'Select Date'
                      : '${_selectedDate!.toLocal()}'.split(' ')[0],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildSectionHeader('Appointment Time', Icons.schedule),
              ElevatedButton.icon(
                onPressed: _selectTime,
                icon: const Icon(Icons.schedule),
                label: Text(
                  _selectedTime == null ? 'Select Time' : _selectedTime!.format(context),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text(
          '+ New Appointment',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DashboardPage(
                  uid: FirebaseAuth.instance.currentUser!.uid,
                ),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          elevation: 8,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildSectionHeader('Patient Name', Icons.person),
                buildInputField(_patientNameController, 'Enter Patient Name'),
                buildSectionHeader('Patient Age', Icons.cake),
                buildInputField(_patientAgeController, 'Enter Patient Age'),
                buildSectionHeader('Email Address', Icons.email),
                buildInputField(_patientEmailController, 'Enter Email Address'),
                buildSectionHeader('Phone Number', Icons.phone),
                buildInputField(_patientPhoneController, 'Enter Phone Number'),
                buildSectionHeader('Purpose of Visit', Icons.description),
                buildInputField(_purposeController, 'Enter Purpose of Visit'),
                buildDateTimePickerRow(),
                buildSectionHeader('Service Type', Icons.medical_services),
                buildDropdown(
                  ['Consultation', 'Surgery', 'Therapy'],
                  'Select Service',
                  _selectedService,
                      (value) {
                    setState(() {
                      _selectedService = value;
                      calculateCharges();
                    });
                  },
                ),
                buildSectionHeader('Additional Fees', Icons.money),
                buildInputField(
                  _additionalFeesController,
                  'Enter Additional Fees',
                  onChanged: (_) => calculateCharges(),
                ),
                buildSectionHeader('Discount', Icons.local_offer),
                buildDropdown(
                  ['10% Discount', '20% Discount', 'No Discount'],
                  'Select Discount',
                  _selectedDiscount,
                      (value) {
                    setState(() {
                      _selectedDiscount = value;
                      calculateCharges();
                    });
                  },
                ),
                buildSectionHeader('Total Amount', Icons.attach_money),
                Text(
                  '₹${totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _saveAppointment,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Appointment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
