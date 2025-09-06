import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/note_tile.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = ''; // Search query

  @override
  Widget build(BuildContext context) {
    final notesProv = Provider.of<NotesProvider>(context);
    final themeProv = Provider.of<ThemeProvider>(context, listen: false);
    final matches = notesProv.search(_query);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dark Notes'),
        actions: [
          // Theme toggle button (dark/light)
          IconButton(
            icon: Icon(themeProv.isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => themeProv.toggle(),
            tooltip: 'Toggle theme',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            // Search input field
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search notes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (matches.isEmpty) {
            return Center(
              child: Text(
                'No notes found. Press + to create one.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          final isGrid = constraints.maxWidth > 600;

          if (isGrid) {
            // Grid layout for wide screens
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: (constraints.maxWidth ~/ 300),
                childAspectRatio: 1.1,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: matches.length,
              itemBuilder: (context, i) {
                final n = matches[i];
                return NoteTile(
                  note: n,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => EditorScreen(note: n)),
                  ),
                  onDelete: () => _confirmDelete(context, n.id),
                );
              },
            );
          } else {
            // List layout for narrow screens
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: matches.length,
              itemBuilder: (context, i) {
                final n = matches[i];
                return SizedBox(
                  height: 140,
                  child: NoteTile(
                    note: n,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => EditorScreen(note: n)),
                    ),
                    onDelete: () => _confirmDelete(context, n.id),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const EditorScreen())),
        tooltip: 'Add new note',
        child: Icon(Icons.add),
      ),
    );
  }

  // Show confirmation dialog to delete a note
  void _confirmDelete(BuildContext ctx, String id) {
    showDialog(
      context: ctx,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete note?'),
          content: const Text('Are you sure you want to delete this note?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Provider.of<NotesProvider>(
                  context,
                  listen: false,
                ).deleteNote(id);
                Navigator.of(context).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
