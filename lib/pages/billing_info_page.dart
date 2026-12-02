import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// BillingInfoPage displays billing information for appointments.
/// It allows users to search for specific billing records based on patient name or appointment ID.
class BillingInfoPage extends StatefulWidget {
  const BillingInfoPage({Key? key}) : super(key: key);

  @override
  _BillingInfoPageState createState() => _BillingInfoPageState();
}

class _BillingInfoPageState extends State<BillingInfoPage> {
  String searchQuery = ''; // Holds the current search input.

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser; // Get the logged-in user.

    // If no user is logged in, display an error screen.
    if (user == null) {
      return Scaffold(
        appBar: _buildAppBar(context),
        body: const Center(
          child: Text(
            'User not logged in!',
            style: TextStyle(fontSize: 16, color: Colors.redAccent),
          ),
        ),
      );
    }

    // Get the user ID of the logged-in user.
    final userId = user.uid;

    return Scaffold(
      appBar: _buildAppBar(context),
      backgroundColor: Colors.white, // Page background is white.
      body: Column(
        children: [
          _buildSearchBar(), // Search bar for filtering billing records.
          _buildBillingList(userId), // List of billing records fetched from Firestore.
        ],
      ),
    );
  }

  /// Builds the app bar with a title and a back button.
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF4A90E2), // Light blue color.
      elevation: 1,
      title: const Text(
        'Billing Information',
        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.pop(context); // Navigate back to the previous screen.
        },
      ),
    );
  }

  /// Builds the search bar for filtering billing records.
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(12),
        child: TextField(
          onChanged: (value) {
            setState(() {
              searchQuery = value.trim(); // Update the search query as the user types.
            });
          },
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            hintText: 'Search by patient name or appointment ID...',
            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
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

  /// Builds the list of billing records fetched from Firestore.
  Widget _buildBillingList(String userId) {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('uid', isEqualTo: userId) // Filter by the current user's ID.
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show a loading indicator while waiting for data.
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            // Display an error message if the query fails.
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(fontSize: 16, color: Colors.redAccent),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            // Display a message if no billing records are available.
            return const Center(
              child: Text(
                'No billing information available.',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            );
          }

          // Filter billing records based on the search query.
          final filteredDocs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final patientName = data['patientName'] ?? '';
            final appointmentId = data['appointmentId'] ?? '';
            return patientName.toLowerCase().contains(searchQuery.toLowerCase()) ||
                appointmentId.toLowerCase().contains(searchQuery.toLowerCase());
          }).toList();

          if (filteredDocs.isEmpty) {
            // Display a message if no matches are found.
            return const Center(child: Text('No matching billing records found.'));
          }

          // Build a list of billing cards.
          return ListView.builder(
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final appointmentData = filteredDocs[index].data() as Map<String, dynamic>;
              return _buildBillingCard(appointmentData);
            },
          );
        },
      ),
    );
  }

  /// Builds a single billing card displaying appointment details.
  Widget _buildBillingCard(Map<String, dynamic> appointmentData) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50], // Slightly lighter grey card background.
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2), // Subtle shadow for depth.
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBillingDetailRow('Appointment ID', appointmentData['appointmentId']),
          _buildBillingDetailRow('Patient', appointmentData['patientName']),
          _buildBillingDetailRow('Date', appointmentData['appointmentDate']),
          _buildBillingDetailRow('Service Type', appointmentData['serviceType']),
          _buildBillingDetailRow('Additional Fees', appointmentData['additionalFees'] ?? 'No Additional Fees'),
          _buildBillingDetailRow('Discount', appointmentData['discount'] ?? 'No Discount'),
          _buildBillingDetailRow('Total Amount', appointmentData['totalAmount']),
        ],
      ),
    );
  }

  /// Helper method to create a row for a billing detail.
  Widget _buildBillingDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        '$label: ${value ?? 'N/A'}',
        style: const TextStyle(fontSize: 14, color: Colors.black54),
      ),
    );
  }
}
