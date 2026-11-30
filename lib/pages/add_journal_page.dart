import 'package:flutter/material.dart';
import '../models/journal_model.dart';

class AddJournalPage extends StatefulWidget {
  final JournalEntry? existingEntry;

  const AddJournalPage({super.key, this.existingEntry});

  @override
  State<AddJournalPage> createState() => _AddJournalPageState();
}

class _AddJournalPageState extends State<AddJournalPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedMood = 'Senang';

  final List<Map<String, dynamic>> _moodOptions = [
    {'label': 'Senang', 'icon': Icons.sentiment_very_satisfied_rounded},
    {'label': 'Tenang', 'icon': Icons.wb_cloudy_rounded},
    {'label': 'Biasa', 'icon': Icons.sentiment_neutral_rounded},
    {'label': 'Lelah', 'icon': Icons.battery_alert_rounded},
    {'label': 'Sedih', 'icon': Icons.water_drop_rounded},
  ];

  final List<Map<String, dynamic>> _quickPrompts = [
    {
      'label': '✨ Hal Disyukuri',
      'text': 'Hari ini aku merasa bersyukur karena...\n'
    },
    {
      'label': '📚 Pelajaran Baru',
      'text': 'Hal baru yang aku pelajari hari ini adalah...\n'
    },
    {
      'label': '🎯 Target Besok',
      'text': 'Hal yang ingin aku capai besok:\n1. '
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _titleController.text = widget.existingEntry!.title;
      _contentController.text = widget.existingEntry!.content;
      _selectedMood = widget.existingEntry!.mood;
    }
  }

  String _getFormattedToday() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveJournal() {
    if (_formKey.currentState!.validate()) {
      final entry = JournalEntry(
        id: widget.existingEntry?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        mood: _selectedMood,
        date: widget.existingEntry?.date ?? _getFormattedToday(),
        isFavorite: widget.existingEntry?.isFavorite ?? false,
      );

      Navigator.pop(context, entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.existingEntry != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Jurnal' : 'Tulis Jurnal Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF81D4FA),
              Color(0xFFE1F5FE),
              Color(0xFFF8FCFF),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF81D4FA)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              size: 16, color: Color(0xFF0288D1)),
                          const SizedBox(width: 6),
                          Text(
                            widget.existingEntry?.date ?? _getFormattedToday(),
                            style: const TextStyle(
                              color: Color(0xFF01579B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFB3E5FC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bagaimana cuaca hatimu hari ini?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF01579B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _moodOptions.map((item) {
                            final label = item['label'] as String;
                            final isSelected = _selectedMood == label;
                            return ChoiceChip(
                              avatar: Icon(
                                item['icon'] as IconData,
                                size: 18,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF0288D1),
                              ),
                              label: Text(label),
                              selected: isSelected,
                              selectedColor: const Color(0xFF0288D1),
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF01579B),
                                fontWeight: FontWeight.w600,
                              ),
                              backgroundColor: const Color(0xFFE1F5FE),
                              onSelected: (_) {
                                setState(() => _selectedMood = label);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Judul Catatan',
                      hintText: 'Contoh: Hari yang cerah di kampus',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.94),
                      prefixIcon: const Icon(Icons.title_rounded,
                          color: Color(0xFF0288D1)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFF81D4FA)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: Color(0xFF0288D1), width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Judul jurnal tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _quickPrompts.map((prompt) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.9),
                            side: const BorderSide(color: Color(0xFF81D4FA)),
                            label: Text(
                              prompt['label']!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF01579B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              final currentText = _contentController.text;
                              final newText = currentText.isEmpty
                                  ? prompt['text']!
                                  : '$currentText\n${prompt['text']!}';
                              _contentController.text = newText;
                              _contentController.selection =
                                  TextSelection.fromPosition(
                                TextPosition(offset: newText.length),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _contentController,
                    maxLines: 7,
                    decoration: InputDecoration(
                      labelText: 'Ceritakan harimu...',
                      alignLabelWithHint: true,
                      hintText:
                          'Tulis hal menarik, pelajaran, atau perasaanmu hari ini...',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.94),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFF81D4FA)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: Color(0xFF0288D1), width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Isi cerita tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0288D1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _saveJournal,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: Text(
                        isEditMode ? 'Simpan Perubahan' : 'Simpan Jurnal',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}