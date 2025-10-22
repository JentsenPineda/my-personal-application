import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ Firebase Auth for sign-out
import 'notepad_screen.dart';
import 'mindfulness_screen.dart';
import 'weather.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> dashboardItems = [
    {'title': 'Travel Diaries', 'image': 'assets/travel_diaries.jpg'},
    {'title': 'Friends', 'image': 'assets/friends.jpg'},
    {'title': 'Family', 'image': 'assets/family.jpg'},
    {'title': 'Diary Note', 'image': 'assets/diary_note.png'},
    {'title': 'Date Plan', 'image': 'assets/date_plan.png'},
    {'title': 'Throwback Feature', 'image': 'assets/throwback_feature.jpg'},
  ];

  void _onItemTapped(int index) async {
    // ✅ Handle Sign Out
    if (index == 4) {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, '/'); // back to login
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _handleTileTap(BuildContext context, String title) {
    if (title == 'Diary Note') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotepadScreen()),
      );
    }
  }

  Widget _getBody() {
    if (_selectedIndex == 0) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Diary',
              style: TextStyle(
                fontSize: 40,
                color: Colors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Life, Logged In',
              style: TextStyle(
                fontSize: 34,
                color: Colors.green[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: dashboardItems.map((item) {
                  return GestureDetector(
                    onTap: () => _handleTileTap(context, item['title']),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              item['image'],
                              width: 130,
                              height: 130,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    } else if (_selectedIndex == 1) {
      return const WeatherPage();
    } else if (_selectedIndex == 2) {
      return MindfulnessScreen();
    } else {
      return const Center(
        child: Text(
          "Coming Soon...",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ],
        ),
      ),
      body: _getBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_add),
            label: 'Diary',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Weather'),
          BottomNavigationBarItem(
            icon: Icon(Icons.spa),
            label: 'Mindfulness',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lock_clock_rounded),
            label: 'Coming Soon',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.exit_to_app),
            label: 'Sign Out',
          ),
        ],
      ),
    );
  }
}
