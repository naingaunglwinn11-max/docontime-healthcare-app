import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'appointment_card.dart';
import 'appointment_creation_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';
import 'appointment_details_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

// DashboardPage: Main page of the dashboard displaying user appointments
class DashboardPage extends StatefulWidget {
  final String? uid; // UID to identify the logged-in user

  const DashboardPage({Key? key, required this.uid}) : super(key: key);

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController(); // Controller for search input
  String _searchQuery = ''; // Holds the current search query

  @override
  void initState() {
    super.initState();
    // Listen for changes in the search input and update the query
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose(); // Dispose controller when the widget is destroyed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 4,
        title: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(widget.uid).get(),
          builder: (context, snapshot) {
            // Loading state
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 24));
            }

            // Error state
            if (snapshot.hasError) {
              return const Text('Error fetching user data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 24));
            }

            // Data fetched successfully
            if (snapshot.hasData && snapshot.data!.exists) {
              final userData = snapshot.data!.data() as Map<String, dynamic>;
              final firstName = userData['firstName'] ?? 'User';
              return Text(
                'Welcome, $firstName!',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 26, letterSpacing: 1.1),
              );
            } else {
              return const Text('Welcome, User!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 24));
            }
          },
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(4.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey[300],
            radius: 50,
            child: ClipOval(
              child: Icon(Icons.local_hospital_outlined, size: 80),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 36),
            onPressed: () {
              // Navigate to ProfilePage
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage(previousPage: 'dashboard')));
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 16, color: Colors.black),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText: 'Search appointments...',
                hintStyle: const TextStyle(color: Colors.black54, fontSize: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Upcoming Appointments Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.event, size: 24, color: Colors.blue),
                const SizedBox(width: 8),
                const Text('Upcoming Appointments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.blue)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Fetching and Filtering Appointments from Firestore
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('uid', isEqualTo: widget.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {

                  return Text('Error: ${snapshot.error}');
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No appointments found.', style: TextStyle(color: Colors.black, fontSize: 16)));
                }

                final appointments = snapshot.data!.docs;

                // Filter appointments based on the search query
                final filteredAppointments = appointments.where((appointment) {
                  final appointmentData = appointment.data() as Map<String, dynamic>;
                  final patientName = appointmentData['patientName']?.toLowerCase() ?? '';
                  final purpose = appointmentData['purpose']?.toLowerCase() ?? '';
                  final appointmentDate = appointmentData['appointmentDate']?.toLowerCase() ?? '';
                  return patientName.contains(_searchQuery.toLowerCase()) ||
                      purpose.contains(_searchQuery.toLowerCase()) ||
                      appointmentDate.contains(_searchQuery.toLowerCase());
                }).toList();

                if (filteredAppointments.isEmpty) {
                  return const Center(child: Text('No matching appointments found.', style: TextStyle(color: Colors.black, fontSize: 16)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: filteredAppointments.length,
                  itemBuilder: (context, index) {
                    final appointment = filteredAppointments[index];
                    final appointmentData = appointment.data() as Map<String, dynamic>;

                    // Appointment data extraction
                    final appointmentId = appointmentData['appointmentId'] ?? 'N/A';
                    final patientName = appointmentData['patientName'] ?? 'No Name';
                    final purpose = appointmentData['purpose'] ?? 'No Purpose';
                    final appointmentDate = appointmentData['appointmentDate'] ?? 'No Date';
                    final appointmentTime = appointmentData['appointmentTime'] ?? 'No Time';
                    final patientAge = int.tryParse(appointmentData['patientAge']?.toString() ?? '0') ?? 0;
                    final patientEmail = appointmentData['patientEmail'] ?? 'Field Missing';
                    final patientPhone = appointmentData['patientPhone'] ?? 'Field Missing';
                    final serviceType = appointmentData['serviceType'] ?? 'No Service';
                    final totalAmount = double.tryParse(appointmentData['totalAmount']?.toString() ?? '0.0') ?? 0.0;
                    final discount = appointmentData['discount'] ?? '0.00';

                    // Render appointment card with details on tap
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AppointmentDetailsPage(
                              patientName: patientName,
                              appointmentDate: appointmentDate,
                              appointmentTime: appointmentTime,
                              purpose: purpose,
                              appointmentId: appointmentId,
                              patientAge: patientAge,
                              patientEmail: patientEmail,
                              patientPhone: patientPhone,
                              serviceType: serviceType,
                              totalAmount: totalAmount,
                              discount: discount,
                            ),
                          ),
                        );
                      },
                      child: AppointmentCard(
                        patientName: patientName,
                        purpose: purpose,
                        appointmentId: appointmentId,
                        date: appointmentDate,
                        time: appointmentTime,
                        trailing: IconButton(
                          icon: const Icon(Icons.check_circle, color: Colors.green),
                          onPressed: () async {
                            // Mark appointment as done
                            await FirebaseFirestore.instance
                                .collection('appointments')
                                .doc(appointment.id)
                                .update({'isDone': true});
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Marked "$patientName" as done.')));
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar for navigation between pages
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blueAccent,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Add Appointment'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
        ],
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => DashboardPage(uid: FirebaseAuth.instance.currentUser!.uid)),
              );
              break;
            case 1:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AppointmentCreationPage()));
              break;
            case 2:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const NotificationsPage()));
              break;
          }
        },
      ),
    );
  }
}
