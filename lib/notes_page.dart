import 'package:flutter/material.dart';
import 'package:notesapp/note.dart';
import 'package:notesapp/notes_database.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final notesDatabase = NotesDatabase();

  final TextEditingController _controller = TextEditingController();

  void addNewNote() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: Text("Add Note"),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: "Enter note content",
        ),
      ),
      actions: [
        TextButton(
          onPressed: (){
            Navigator.pop(context);
            _controller.clear();
          }, 
          child: Text("Cancel"))

        ,
        TextButton(
          onPressed: (){
            try{
              final newNote = Note(content: _controller.text);
              notesDatabase.createNote(newNote);
              Navigator.pop(context);
              _controller.clear();
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error adding note: $e")),
              );
            }
          },
          child: Text("Save"))
      ],
    ));
  }

  void updateNote(Note oldNote) {
    _controller.text = oldNote.content;
    showDialog(context: context, builder: (context) => AlertDialog(
      title: Text("Edit Note"),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: "Update note content",
        ),
      ),
      actions: [
        TextButton(
          onPressed: (){
            Navigator.pop(context);
            _controller.clear();
          }, 
          child: Text("Cancel"))

        ,
        TextButton(
          onPressed: (){
            try{
              notesDatabase.updateNote(oldNote, _controller.text);
              Navigator.pop(context);
              _controller.clear();
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error updating note: $e")),
              );
            }
          },
          child: Text("Update"))
      ],
    ));
  }

  void deleteNote(Note note) {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: Text("Delete Note"),
      content: Text("Are you sure you want to delete this note?"),
      actions: [
        TextButton(
          onPressed: (){
            Navigator.pop(context);
          },
          child: Text("Cancel")),
        TextButton(
          onPressed: (){
            try{
              notesDatabase.deleteNote(note);
              Navigator.pop(context);
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error deleting note: $e")),
              );
            }
          },
          child: Text("Delete"))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notes')),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addNewNote();
        },
        child: Icon(Icons.add),
      ),

      body: StreamBuilder<List<Note>>(
        stream: notesDatabase.stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final notes = snapshot.data!;
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return ListTile(
                title: Text(note.content),
                trailing: SizedBox(
                  width: 100,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          updateNote( note);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () {
                          deleteNote( note);
                        },
                      ),

                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
