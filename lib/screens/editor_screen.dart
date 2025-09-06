import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';

class EditorScreen extends StatefulWidget {
  final Note? note;
  const EditorScreen({this.note, super.key}); // super.key usado

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  // Controllers for the note title and content
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load existing note data if editing
    if (widget.note != null) {
      _titleCtrl.text = widget.note!.title;
      _contentCtrl.text = widget.note!.content;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  // Save the note (add new or update existing)
  Future<void> _save() async {
    final notesProv = Provider.of<NotesProvider>(context, listen: false);
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (widget.note == null) {
      // Do nothing if both fields are empty
      if (title.isEmpty && content.isEmpty) return;
      await notesProv.addNote(title, content); // Add new note
    } else {
      await notesProv.updateNote(
        widget.note!.id,
        title,
        content,
      ); // Update existing note
    }

    // ✅ Use context only if the widget is still mounted
    if (!mounted) return;
    Navigator.of(context).pop(); // Close editor
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'New Note'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'Title'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _contentCtrl,
                decoration: const InputDecoration(
                  hintText: 'Write your note...',
                ),
                maxLines: null,
                expands: true,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _save,
        tooltip: 'Save Note',
        child: const Icon(Icons.check),
      ),
    );
  }
}
