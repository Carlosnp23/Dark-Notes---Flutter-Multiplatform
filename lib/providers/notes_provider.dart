import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import 'package:uuid/uuid.dart';

/// NotesProvider handles the list of notes, including add, update, delete, search,
/// and persists them using SharedPreferences in JSON format.
class NotesProvider with ChangeNotifier {
  static const _key = 'notes_json'; // Key used in SharedPreferences
  final SharedPreferences prefs;
  final _uuid = Uuid(); // UUID generator for unique note IDs

  List<Note> _notes = [];
  // Return an unmodifiable copy of the notes list
  List<Note> get notes => List.unmodifiable(_notes);

  // Constructor: load notes from SharedPreferences
  NotesProvider(this.prefs) {
    loadNotes();
  }

  /// Load notes from SharedPreferences
  void loadNotes() {
    final raw = prefs.getString(_key);
    if (raw != null) {
      final List list = jsonDecode(raw);
      _notes =
          list.map((e) => Note.fromMap(Map<String, dynamic>.from(e))).toList()
            ..sort(
              (a, b) => b.updatedAt.compareTo(a.updatedAt),
            ); // newest first
    }
    notifyListeners();
  }

  /// Save current notes list to SharedPreferences
  Future<void> _save() async {
    final data = jsonEncode(_notes.map((n) => n.toMap()).toList());
    await prefs.setString(_key, data);
  }

  /// Add a new note
  Future<void> addNote(String title, String content) async {
    final note = Note(id: _uuid.v4(), title: title, content: content);
    _notes.insert(0, note); // insert at the beginning
    await _save();
    notifyListeners();
  }

  /// Update an existing note by id
  Future<void> updateNote(String id, String title, String content) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx == -1) return; // Note not found
    _notes[idx].title = title;
    _notes[idx].content = content;
    _notes[idx].updatedAt = DateTime.now(); // update timestamp
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt)); // newest first
    await _save();
    notifyListeners();
  }

  /// Delete a note by id
  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _save();
    notifyListeners();
  }

  /// Search notes by query (case-insensitive)
  List<Note> search(String query) {
    if (query.trim().isEmpty) return notes; // return all if query is empty
    final q = query.toLowerCase();
    return _notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q),
        )
        .toList();
  }
}
