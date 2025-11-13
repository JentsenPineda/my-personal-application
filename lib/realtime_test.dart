import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class RealtimeTestPage extends StatefulWidget {
  const RealtimeTestPage({super.key});

  @override
  State<RealtimeTestPage> createState() => _RealtimeTestPageState();
}

class _RealtimeTestPageState extends State<RealtimeTestPage> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseDatabase.instance.ref();
  final _controller = TextEditingController();

  Future<void> _saveNote() async {
    final user = _auth.currentUser;
    if (user == null || _controller.text.isEmpty) return;

    final noteRef = _db.child('users').child(user.uid).child('notes').push();
    await noteRef.set({
      'content': _controller.text,
      'date': DateTime.now().toIso8601String(),
    });

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Realtime Database Test")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _db.child('users').child(user!.uid).child('notes').onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasData &&
                    snapshot.data!.snapshot.value != null) {
                  final data = Map<String, dynamic>.from(
                      (snapshot.data! as DatabaseEvent).snapshot.value as Map);

                  final notes = data.entries.map((e) {
                    final note = Map<String, dynamic>.from(e.value);
                    return ListTile(
                      title: Text(note['content'] ?? ''),
                      subtitle: Text(note['date'] ?? ''),
                    );
                  }).toList();

                  return ListView(children: notes);
                }

                return const Center(child: Text("No notes yet."));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type something...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _saveNote,
                  child: const Text("Save"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
