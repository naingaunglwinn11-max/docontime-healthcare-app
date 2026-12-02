import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'patient_profile_page.dart';

class PatientInfoPage extends StatefulWidget {
  final String uid; // UID of the authenticated user
  const PatientInfoPage({Key? key, required this.uid, required String patientId}) : super(key: key);

  @override
  _PatientInfoPageState createState() => _PatientInfoPageState();
}

class _PatientInfoPageState extends State<PatientInfoPage> {
  String searchQuery = ''; // Holds the current search query

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App Bar
      appBar: AppBar(
        title: const Text(
          'Patients',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(),

          // Display appointments using StreamBuilder
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _fetchAppointments(),
              builder: (context, snapshot) {
                // Handle loading state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Handle error state
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                // Handle empty data state
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No appointments found.'));
                }

                // Filter appointments based on search query
                final filteredAppointments = _filterAppointments(snapshot.data!.docs);

                if (filteredAppointments.isEmpty) {
                  return const Center(child: Text('No matching patients found.'));
                }

                // Build ListView for filtered appointments
                return _buildAppointmentList(filteredAppointments);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the search bar for filtering patients
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(12),
        child: TextField(
          onChanged: (value) {
            setState(() {
              searchQuery = value.trim();
            });
          },
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            hintText: 'Search by patient name...',
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  /// Fetches appointments for the current user from Firestore
  Stream<QuerySnapshot> _fetchAppointments() {
    return FirebaseFirestore.instance
        .collection('appointments')
        .where('uid', isEqualTo: widget.uid)
        .snapshots();
  }

  /// Filters appointments based on the search query
  List<QueryDocumentSnapshot> _filterAppointments(List<QueryDocumentSnapshot> docs) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final patientName = data['patientName'] ?? '';
      return patientName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  /// Builds the ListView for displaying filtered appointments
  Widget _buildAppointmentList(List<QueryDocumentSnapshot> appointments) {
    return ListView.builder(
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointmentData = appointments[index].data() as Map<String, dynamic>;

        // Extract appointment details
        final String patientName = appointmentData['patientName'];
        final String patientId = appointmentData['patientID'];
        final String patientAge = appointmentData['patientAge'].toString();
        final String imageUrl = appointmentData['patientImage'] ?? '';

        return _buildAppointmentTile(patientName, patientId, patientAge, imageUrl);
      },
    );
  }

  /// Builds a single appointment tile
  Widget _buildAppointmentTile(
      String patientName,
      String patientId,
      String patientAge,
      String imageUrl,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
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
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: _buildPatientImage(imageUrl),
          title: Text(
            patientName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = LinearGradient(
                  colors: [Colors.blueAccent, Colors.indigo],
                ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
            ),
          ),
          subtitle: Text(
            'ID: $patientId\nAge: $patientAge',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.blueAccent,
          ),
          onTap: () => _navigateToPatientProfile(patientId),
        ),
      ),
    );
  }

  /// Builds the patient image widget
  Widget _buildPatientImage(String imageUrl) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
        image: imageUrl.isEmpty
            ? null
            : DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover),
      ),
      child: imageUrl.isEmpty ? const Icon(Icons.person_outline) : null,
    );
  }

  /// Navigates to the patient's profile page
  void _navigateToPatientProfile(String patientId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientProfilePage(
          patientId: patientId,
          uid: widget.uid,
        ),
      ),
    );
  }
}
