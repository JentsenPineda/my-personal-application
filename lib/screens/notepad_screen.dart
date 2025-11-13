import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'add_note_screen.dart';
import 'mindfulness_screen.dart';
import 'weather.dart';
import '../firebase_initializer.dart';

class NotepadScreen extends StatefulWidget {
  const NotepadScreen({super.key});

  @override
  State<NotepadScreen> createState() => _NotepadScreenState();
}

class _NotepadScreenState extends State<NotepadScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseInitializer.database.ref();

  Future<void> _addNoteToDatabase(Map<String, dynamic> noteData) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _dbRef.child('users').child(user.uid).child('notes').push().set({
      'content': noteData['content'],
      'mood': noteData['mood'],
      'date': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _deleteNoteFromDatabase(String noteId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _dbRef.child('users').child(user.uid).child('notes').child(noteId).remove();
  }

  Future<void> _editNoteInDatabase(String noteId, String updatedText) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _dbRef.child('users').child(user.uid).child('notes').child(noteId).update({
      'content': updatedText,
      'date': DateTime.now().toIso8601String(),
    });
  }

  void _navigateToAddNote() async {
    final newNote = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddNoteScreen()),
    );

    if (newNote != null && newNote is Map<String, dynamic>) {
      await _addNoteToDatabase(newNote);
    }
  }

  void _editNoteDialog(String noteId, String currentText) {
    final TextEditingController editController = TextEditingController(text: currentText);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Note'),
        content: TextField(
          controller: editController,
          maxLines: null,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Update your note here',
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedText = editController.text.trim();
              if (updatedText.isNotEmpty) {
                _editNoteInDatabase(noteId, updatedText);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.sticky_note_2_rounded, color: Colors.yellow),
            SizedBox(width: 8),
            Text("Notes", style: TextStyle(color: Colors.black)),
          ],
        ),
      ),
      body: user == null
          ? const Center(child: Text("Please log in to view your notes."))
          : StreamBuilder<DatabaseEvent>(
              stream: _dbRef.child('users').child(user.uid).child('notes').onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/empty_notes.png', height: 160),
                        const SizedBox(height: 20),
                        const Text(
                          "No notes yet",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Tap + to start writing your first diary entry!",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                final rawData = snapshot.data!.snapshot.value;
                if (rawData is! Map) {
                  return const Center(child: Text("No notes found."));
                }

                final data = Map<String, dynamic>.from(rawData);
                final notes = data.entries.map((entry) {
                  final noteId = entry.key;
                  final noteData = Map<String, dynamic>.from(entry.value);
                  return {
                    'id': noteId,
                    'content': noteData['content'],
                    'mood': noteData['mood'],
                    'date': noteData['date'],
                  };
                }).toList();

                notes.sort((a, b) => DateTime.parse(b['date'])
                    .compareTo(DateTime.parse(a['date'])));

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    final content = note['content'] ?? '';
                    final mood = note['mood'] ?? '';
                    final date = DateTime.tryParse(note['date'] ?? '');

                    return Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => _editNoteDialog(note['id'], content),
                        title: Text(
                          content.split("\n").first,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (content.split("\n").length > 1)
                              Text(
                                content.split("\n")[1],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(mood, style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 8),
                                if (date != null)
                                  Text(
                                    "${date.day}/${date.month}/${date.year} • ${TimeOfDay.fromDateTime(date).format(context)}",
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _deleteNoteFromDatabase(note['id']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.yellow,
        onPressed: _navigateToAddNote,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
