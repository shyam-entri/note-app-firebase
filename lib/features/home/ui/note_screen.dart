import 'package:firebase_sample/features/create_note/ui/create_note_screen.dart';
import 'package:firebase_sample/features/home/model/note_model.dart';
import 'package:firebase_sample/services/auth_services.dart';
import 'package:firebase_sample/services/firestore_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NoteScreen extends StatelessWidget {
  final _authServices = AuthServices();

  NoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Notes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await _authServices.signOut(context);
            },
            icon: Icon(CupertinoIcons.power, color: Colors.white),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<NoteModel>>(
          stream: FirestoreService.getNotes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final notes = snapshot.data ?? [];

            if (notes.isEmpty) {
              return Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.note_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.0),
                    Text(
                      "No notes yet",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    Text(
                      "Tap on the + button to create your first note",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Card(
                    elevation: 4.0,
                    color: Colors.grey.shade100,
                    child: ListTile(
                      title: Text(
                        note.title,
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(note.content, style: TextStyle(fontSize: 16.0)),
                          SizedBox(height: 8.0),
                          Text(
                            _formatDate(note.updatedAt),
                            style: TextStyle(fontSize: 14.0),
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _navigateToEditNote(context, note);
                          } else if (value == 'delete') {
                            _showDeleteConfirmation(context, note);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              spacing: 8.0,
                              children: [
                                Icon(
                                  Icons.edit,
                                  size: 20.0,
                                  color: Colors.green,
                                ),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              spacing: 8.0,
                              children: [
                                Icon(
                                  Icons.delete,
                                  size: 20.0,
                                  color: Colors.red,
                                ),
                                Text('Delete'),
                              ],
                            ),
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              padding: EdgeInsets.all(16.0),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateNoteScreen()),
          );
        },
        backgroundColor: Colors.blue.shade600,
        child: Icon(Icons.add, size: 30, color: Colors.white),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showDeleteConfirmation(BuildContext context, NoteModel note) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text('Delete Note'),
          content: Text('Are you sure you want to delete "${note.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);

                await FirestoreService.deleteNote(note.id!);

                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('Note deleted successfully')),
                );
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void _navigateToEditNote(BuildContext ctx, NoteModel note) {
    Navigator.push(
      ctx,
      MaterialPageRoute(builder: (ctx) => CreateNoteScreen(note: note)),
    );
  }
}
