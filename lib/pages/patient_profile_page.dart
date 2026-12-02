import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientProfilePage extends StatelessWidget {
  final String patientId; // ID of the patient
  final String uid; // User ID of the logged-in doctor or staff

  const PatientProfilePage({
    Key? key,
    required this.patientId,
    required this.uid,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getPatientProfile(patientId, uid),
      builder: (context, snapshot) {
        // Show loading indicator while fetching data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Display error message if fetching fails
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        // Show message if no patient data is found
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text('No patient data found')),
          );
        }

        // Extract patient data
        Map<String, dynamic> patient = snapshot.data!;
        String firstName = patient['name']?.split(' ').first ?? 'Patient';

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.blueAccent,
            elevation: 0,
            title: Text(
              '$firstName Profile',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          backgroundColor: Colors.white,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display patient information
                _buildPatientInfoCard(patient),
                const SizedBox(height: 20),
                const Text(
                  'Visits:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                // Display patient visits
                Expanded(child: _buildVisitsList()),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Fetches patient profile data from Firestore
  Future<Map<String, dynamic>> _getPatientProfile(String patientId, String uid) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('patientID', isEqualTo: patientId)
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        throw Exception('Patient not found');
      }

      var doc = snapshot.docs.first;
      var appointmentData = doc.data() as Map<String, dynamic>;

      return {
        'name': appointmentData['patientName'],
        'age': appointmentData['patientAge'],
        'email': appointmentData['patientEmail'],
        'phone': appointmentData['patientPhone'],
        'patientId': appointmentData['patientID'],
      };
    } catch (e) {
      throw Exception('Error fetching patient profile: $e');
    }
  }

  /// Builds the patient information card
  Widget _buildPatientInfoCard(Map<String, dynamic> patient) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF0F4FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          _buildPatientAvatar(),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                patient['name'] ?? 'Patient Name',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text('Age: ${patient['age'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 16, color: Colors.black54)),
              Text('Email: ${patient['email'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 16, color: Colors.black54)),
              Text('Phone: ${patient['phone'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 16, color: Colors.black54)),
              Text('Patient ID: ${patient['patientId'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 16, color: Colors.black54)),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the patient avatar widget
  Widget _buildPatientAvatar() {
    return Container(
      height: 80,
      width: 80,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: const Icon(Icons.person, size: 40, color: Colors.black54),
    );
  }

  /// Fetches patient visits from Firestore
  Future<List<Map<String, dynamic>>> _getPatientAppointments(String patientId, String uid) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('patientID', isEqualTo: patientId)
          .where('uid', isEqualTo: uid)
          .get();

      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      throw Exception('Error fetching patient appointments: $e');
    }
  }

  /// Builds the list of patient visits
  Widget _buildVisitsList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getPatientAppointments(patientId, uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No visits found'));
        }

        List<Map<String, dynamic>> visits = snapshot.data!;

        return ListView.builder(
          itemCount: visits.length,
          itemBuilder: (context, index) {
            var visit = visits[index];
            return _buildVisitCard(visit);
          },
        );
      },
    );
  }

  /// Builds a single visit card
  Widget _buildVisitCard(Map<String, dynamic> visit) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF0F4FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Appointment ID: ${visit['appointmentId'] ?? 'N/A'}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text('Date: ${visit['appointmentDate'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 14, color: Colors.black54)),
          Text('Purpose: ${visit['purpose'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 14, color: Colors.black54)),
          Text('Service: ${visit['serviceType'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }
}
