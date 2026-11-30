import 'package:flutter/material.dart';

import '../models/journal_model.dart';
import 'add_journal_page.dart';

class DetailJournalPage extends StatefulWidget {
  final JournalEntry entry;

  const DetailJournalPage({super.key, required this.entry});

  @override
  State<DetailJournalPage> createState() => _DetailJournalPageState();
}

class _DetailJournalPageState extends State<DetailJournalPage> {
  late JournalEntry _currentEntry;

  @override
  void initState() {
    super.initState();
    _currentEntry = widget.entry;
  }

  void _toggleFavorite() {
    setState(() {
      _currentEntry.isFavorite = !_currentEntry.isFavorite;
    });
    Navigator.pop(context, 'update');
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text(
          'Catatan jurnal yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, 'delete');
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wordCount = _currentEntry.content
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Detail Jurnal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _currentEntry.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: _currentEntry.isFavorite
                  ? const Color(0xFFFFB300)
                  : const Color(0xFF01579B),
              size: 28,
            ),
            tooltip: 'Tandai Favorit',
          ),
          IconButton(
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            tooltip: 'Hapus Jurnal',
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF81D4FA), Color(0xFFE1F5FE), Color(0xFFF8FCFF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      backgroundColor: Colors.white.withValues(alpha: 0.92),
                      side: const BorderSide(color: Color(0xFF81D4FA)),
                      avatar: const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: Color(0xFF0288D1),
                      ),
                      label: Text(
                        _currentEntry.date,
                        style: const TextStyle(
                          color: Color(0xFF01579B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Chip(
                      backgroundColor: Colors.white.withValues(alpha: 0.92),
                      side: const BorderSide(color: Color(0xFF81D4FA)),
                      avatar: const Icon(
                        Icons.wb_sunny_rounded,
                        size: 16,
                        color: Color(0xFFFFA000),
                      ),
                      label: Text(
                        'Mood: ${_currentEntry.mood}',
                        style: const TextStyle(
                          color: Color(0xFF01579B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Chip(
                      backgroundColor: Colors.white.withValues(alpha: 0.92),
                      side: const BorderSide(color: Color(0xFF81D4FA)),
                      avatar: const Icon(
                        Icons.notes_rounded,
                        size: 16,
                        color: Color(0xFF26A69A),
                      ),
                      label: Text(
                        '$wordCount kata',
                        style: const TextStyle(
                          color: Color(0xFF01579B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  _currentEntry.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF01579B),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF81D4FA)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0288D1).withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    _currentEntry.content,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.7,
                      color: Color(0xFF263238),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      foregroundColor: const Color(0xFF0288D1),
                      side: const BorderSide(
                        color: Color(0xFF0288D1),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final updated = await Navigator.push<JournalEntry>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddJournalPage(existingEntry: _currentEntry),
                        ),
                      );
                      if (updated != null && context.mounted) {
                        Navigator.pop(context, updated);
                      }
                    },
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text(
                      'Edit Catatan Ini',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
