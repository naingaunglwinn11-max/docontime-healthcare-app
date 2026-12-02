import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final String patientName;
  final String purpose;
  final String appointmentId;
  final String date;
  final String time;
  final Widget? trailing; // Add a trailing parameter for the icon button

  const AppointmentCard({
    Key? key,
    required this.patientName,
    required this.purpose,
    required this.appointmentId,
    required this.date,
    required this.time,
    this.trailing, // Add trailing to constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align items to the left and right
          children: [
            // Column for patient details
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Patient Name
                Text(
                  'Patient: $patientName',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 8),

                // Purpose
                Text(
                  'Purpose: $purpose',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),

                // Date and Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Date: $date',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      'Time: $time',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Appointment ID (optional, for debugging or display purposes)
                Text(
                  'Appointment ID: $appointmentId',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            // The trailing widget (IconButton or any other widget)
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}