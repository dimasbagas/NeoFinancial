import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('DAFTAR CATATAN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: provider.notes.isEmpty
            ? Center(
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.note_alt_rounded, size: 64, color: Colors.cyan),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada catatan.\nBuat memo barumu!',
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                itemCount: provider.notes.length,
                itemBuilder: (context, index) {
                  final note = provider.notes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => _showNoteDialog(context, provider, note: note),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.cyan.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: const Icon(Icons.description_rounded, color: Colors.cyan),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note.title,
                                  style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  note.content,
                                  style: AppTheme.labelSm.copyWith(
                                    color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.negative),
                            onPressed: () => _deleteNote(context, provider, note.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showNoteDialog(context, provider),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showNoteDialog(
    BuildContext context,
    FinanceProvider provider, {
    Note? note,
  }) {
    final isEditing = note != null;
    final titleController = TextEditingController(text: isEditing ? note.title : '');
    final contentController = TextEditingController(text: isEditing ? note.content : '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: Text(isEditing ? 'Edit Catatan' : 'Tambah Catatan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(labelText: 'Isi Memo'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  maxLines: 5,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
            ),
            PrimaryButton(
              label: isEditing ? 'SIMPAN' : 'TAMBAH',
              width: 120,
              onPressed: () async {
                final title = titleController.text.trim();
                final content = contentController.text.trim();
                if (title.isNotEmpty && content.isNotEmpty) {
                  if (isEditing) {
                    await provider.deleteNote(note.id);
                  }
                  final newNote = Note(
                    id: isEditing ? note.id : DateTime.now().toString(),
                    title: title,
                    content: content,
                    date: DateTime.now(),
                  );
                  await provider.addNote(newNote);
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteNote(BuildContext context, FinanceProvider provider, String id) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: const Text('Hapus Catatan'),
          content: const Text('Kamu yakin ingin membuang catatan ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                await provider.deleteNote(id);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Hapus', style: TextStyle(color: AppTheme.negative, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

