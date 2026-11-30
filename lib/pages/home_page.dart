import 'package:flutter/material.dart';

import '../models/journal_model.dart';
import '../services/storage_service.dart';
import 'add_journal_page.dart';
import 'detail_journal_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StorageService _storageService = StorageService();
  final TextEditingController _searchController = TextEditingController();

  List<JournalEntry> _journals = [];
  bool _onlyFavorites = false;
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final loadedData = await _storageService.loadJournals();
    setState(() {
      _journals = loadedData;
      _isLoading = false;
    });
  }

  Future<void> _saveData() async {
    await _storageService.saveJournals(_journals);
  }

  void _showNotification(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.delete_sweep_rounded : Icons.check_circle_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError
            ? Colors.red.shade600
            : const Color(0xFF0277BD),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi ☀️';
    if (hour < 15) return 'Selamat Siang 🌤️';
    if (hour < 18) return 'Selamat Sore 🌅';
    return 'Selamat Malam 🌙';
  }

  String _getTopMood() {
    if (_journals.isEmpty) return '-';
    final Map<String, int> counts = {};
    for (var j in _journals) {
      counts[j.mood] = (counts[j.mood] ?? 0) + 1;
    }
    var topEntry = counts.entries.first;
    for (var entry in counts.entries) {
      if (entry.value > topEntry.value) {
        topEntry = entry;
      }
    }
    return topEntry.key;
  }

  List<JournalEntry> get _displayedJournals {
    return _journals.where((j) {
      final matchesFav = !_onlyFavorites || j.isFavorite;
      final matchesQuery =
          _searchQuery.isEmpty ||
          j.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          j.content.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFav && matchesQuery;
    }).toList();
  }

  Map<String, dynamic> _getMoodStyle(String mood) {
    switch (mood) {
      case 'Senang':
        return {
          'icon': Icons.sentiment_very_satisfied_rounded,
          'color': const Color(0xFFFFA000),
          'badgeBg': const Color(0xFFFFF8E1),
        };
      case 'Tenang':
        return {
          'icon': Icons.wb_cloudy_rounded,
          'color': const Color(0xFF0288D1),
          'badgeBg': const Color(0xFFE1F5FE),
        };
      case 'Lelah':
        return {
          'icon': Icons.battery_alert_rounded,
          'color': const Color(0xFFFF7043),
          'badgeBg': const Color(0xFFFBE9E7),
        };
      case 'Sedih':
        return {
          'icon': Icons.water_drop_rounded,
          'color': const Color(0xFF5C6BC0),
          'badgeBg': const Color(0xFFE8EAF6),
        };
      default:
        return {
          'icon': Icons.sentiment_neutral_rounded,
          'color': const Color(0xFF26A69A),
          'badgeBg': const Color(0xFFE0F2F1),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final favCount = _journals.where((j) => j.isFavorite).length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0288D1).withValues(alpha: 0.15),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: Color(0xFF0277BD),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0277BD),
                  ),
                ),
                const Text(
                  'Jurnal Harian',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF01579B),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF81D4FA), Color(0xFFE1F5FE), Color(0xFFF8FCFF)],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF29B6F6),
                            Color(0xFF0277BD),
                            Color(0xFF01579B),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0277BD)
                                .withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -25,
                            top: -25,
                            child: CircleAvatar(
                              radius: 55,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                          Positioned(
                            left: -20,
                            bottom: -30,
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.08,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStat(
                                      'Total Jurnal',
                                      '${_journals.length}',
                                      Icons.menu_book_rounded,
                                    ),
                                    Container(
                                      width: 1,
                                      height: 38,
                                      color: Colors.white24,
                                    ),
                                    _buildStat(
                                      'Favorit',
                                      '$favCount',
                                      Icons.star_rounded,
                                    ),
                                    Container(
                                      width: 1,
                                      height: 38,
                                      color: Colors.white24,
                                    ),
                                    _buildStat(
                                      'Mood Utama',
                                      _getTopMood(),
                                      Icons.wb_sunny_rounded,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.format_quote_rounded,
                                        color: Color(0xFFFFE082),
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Setiap hari punya cerita berharga untuk dikenang.',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari judul atau isi catatan...',
                          hintStyle: TextStyle(
                            color: Colors.blueGrey.shade400,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF0288D1),
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.9),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFB3E5FC),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF0288D1),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Semua Catatan'),
                            selected: !_onlyFavorites,
                            selectedColor: const Color(0xFF0288D1),
                            labelStyle: TextStyle(
                              color: !_onlyFavorites
                                  ? Colors.white
                                  : const Color(0xFF01579B),
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.85,
                            ),
                            onSelected: (_) =>
                                setState(() => _onlyFavorites = false),
                          ),
                          const SizedBox(width: 10),
                          ChoiceChip(
                            label: const Text('Momen Favorit ⭐'),
                            selected: _onlyFavorites,
                            selectedColor: const Color(0xFFFFB300),
                            labelStyle: TextStyle(
                              color: _onlyFavorites
                                  ? Colors.black87
                                  : const Color(0xFF01579B),
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.85,
                            ),
                            onSelected: (_) =>
                                setState(() => _onlyFavorites = true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _displayedJournals.isEmpty
                          ? Center(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFB3E5FC),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.cloud_queue_rounded,
                                      size: 64,
                                      color: Color(0xFF29B6F6),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'Catatan tidak ditemukan'
                                          : 'Belum ada jurnal tersimpan',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Color(0xFF01579B),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'Coba kata kunci lain untuk mencari jurnalmu.'
                                          : 'Tekan tombol biru di bawah untuk mulai menulis cerita hari ini.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.blueGrey.shade600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 85),
                              itemCount: _displayedJournals.length,
                              itemBuilder: (context, index) {
                                final entry = _displayedJournals[index];
                                final moodStyle = _getMoodStyle(entry.mood);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: entry.isFavorite
                                          ? const Color(0xFFFFE082)
                                          : const Color(0xFFB3E5FC),
                                      width: entry.isFavorite ? 1.5 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0288D1)
                                            .withValues(alpha: 0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () async {
                                      final action = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              DetailJournalPage(entry: entry),
                                        ),
                                      );

                                      if (action == 'delete') {
                                        setState(() {
                                          _journals.removeWhere(
                                            (item) => item.id == entry.id,
                                          );
                                        });
                                        await _saveData();
                                        _showNotification(
                                          'Catatan jurnal dihapus',
                                          isError: true,
                                        );
                                      } else if (action == 'update') {
                                        setState(() {});
                                        await _saveData();
                                        _showNotification(
                                          'Status favorit diperbarui',
                                        );
                                      } else if (action is JournalEntry) {
                                        setState(() {
                                          final idx = _journals.indexWhere(
                                            (item) => item.id == action.id,
                                          );
                                          if (idx != -1) {
                                            _journals[idx] = action;
                                          }
                                        });
                                        await _saveData();
                                        _showNotification(
                                          'Catatan jurnal berhasil diperbarui!',
                                        );
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color:
                                                  moodStyle['badgeBg'] as Color,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Icon(
                                              moodStyle['icon'] as IconData,
                                              color:
                                                  moodStyle['color'] as Color,
                                              size: 28,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        entry.title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Color(
                                                            0xFF01579B,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (entry.isFavorite)
                                                      const Icon(
                                                        Icons.star_rounded,
                                                        size: 22,
                                                        color: Color(
                                                          0xFFFFB300,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  entry.content,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    color: Colors
                                                        .blueGrey
                                                        .shade700,
                                                    height: 1.4,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFE1F5FE,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        entry.date,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Color(
                                                            0xFF0277BD,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            moodStyle['badgeBg']
                                                                as Color,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        entry.mood,
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              moodStyle['color']
                                                                  as Color,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0288D1),
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () async {
          final newEntry = await Navigator.push<JournalEntry>(
            context,
            MaterialPageRoute(builder: (_) => const AddJournalPage()),
          );

          if (newEntry != null) {
            setState(() {
              _journals.insert(0, newEntry);
            });
            await _saveData();
            _showNotification('Jurnal baru berhasil disimpan!');
          }
        },
        icon: const Icon(Icons.edit_rounded),
        label: const Text(
          'Tulis Jurnal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFFE082), size: 18),
            const SizedBox(width: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
