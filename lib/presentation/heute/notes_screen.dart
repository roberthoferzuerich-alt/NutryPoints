import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/local_storage_service.dart';

class NotesScreen extends StatefulWidget {
  final DateTime? date;

  const NotesScreen({super.key, this.date});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final LocalStorageService _storage = LocalStorageService();
  late final TextEditingController _textController;
  late final DateTime _selectedDate;
  final Set<String> _selectedTags = {};
  bool _isLoading = true;
  bool _hasExistingNote = false;

  static const List<Map<String, String>> _availableTags = [
    {'emoji': '😷', 'name': 'Abgeschlagen'},
    {'emoji': '🤧', 'name': 'Allergie'},
    {'emoji': '⚖️', 'name': 'Ausgeglichen'},
    {'emoji': '🤪', 'name': 'Ausgelassen'},
    {'emoji': '💣', 'name': 'Bauchschmerzen'},
    {'emoji': '💨', 'name': 'Blähungen'},
    {'emoji': '🍩', 'name': 'Cheatday'},
    {'emoji': '🙏', 'name': 'Dankbar'},
    {'emoji': '🥺', 'name': 'Depressiv'},
    {'emoji': '💩', 'name': 'Durchfall'},
    {'emoji': '💪', 'name': 'Energieschub'},
    {'emoji': '🧘', 'name': 'Entspannt'},
    {'emoji': '🤮', 'name': 'Erbrechen'},
    {'emoji': '🏆', 'name': 'Erfolg'},
    {'emoji': '🤒', 'name': 'Erkältung'},
    {'emoji': '😴', 'name': 'Erschöpft'},
    {'emoji': '🍔', 'name': 'Essattacke'},
    {'emoji': '🍿', 'name': 'Filmabend'},
    {'emoji': '😑', 'name': 'Gelangweilt'},
    {'emoji': '🙂', 'name': 'Gesund'},
    {'emoji': '🍀', 'name': 'Glücklich'},
    {'emoji': '😋', 'name': 'Gute Laune'},
    {'emoji': '🛌', 'name': 'Guter Schlaf'},
    {'emoji': '🍕', 'name': 'Heißhunger'},
    {'emoji': '🧐', 'name': 'Konzentriert'},
    {'emoji': '🤯', 'name': 'Kopfschmerzen'},
    {'emoji': '🏥', 'name': 'Krankenhaus'},
    {'emoji': '💔', 'name': 'Liebeskummer'},
    {'emoji': '💊', 'name': 'Medikation'},
    {'emoji': '🥵', 'name': 'Migräne'},
    {'emoji': '✊', 'name': 'Motiviert'},
    {'emoji': '🦠', 'name': 'Neurodermitis'},
    {'emoji': '🥳', 'name': 'Party'},
    {'emoji': '🙁', 'name': 'Schlechte Laune'},
    {'emoji': '👻', 'name': 'Schlechter Schlaf'},
    {'emoji': '🥇', 'name': 'Stolz'},
    {'emoji': '🤬', 'name': 'Stress'},
    {'emoji': '😈', 'name': 'Unzufrieden'},
    {'emoji': '🌴', 'name': 'Urlaub'},
    {'emoji': '🥰', 'name': 'Verliebt'},
    {'emoji': '🚽', 'name': 'Verstopfung'},
    {'emoji': '😌', 'name': 'Zufrieden'},
    {'emoji': '🤢', 'name': 'Übelkeit'},
  ];

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.date ?? DateTime.now();
    _textController = TextEditingController();
    _loadNoteData();
  }

  Future<void> _loadNoteData() async {
    final key = _dateKey(_selectedDate);
    final text = await _storage.getNoteText(key);
    final tags = await _storage.getNoteTags(key);

    if (mounted) {
      setState(() {
        _textController.text = text;
        _selectedTags.addAll(tags);
        _hasExistingNote = text.trim().isNotEmpty || tags.isNotEmpty;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final key = _dateKey(_selectedDate);
    await _storage.saveNoteText(key, _textController.text.trim());
    await _storage.saveNoteTags(key, _selectedTags.toList());

    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notizen erfolgreich gespeichert!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteNote() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Notiz löschen?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Möchtest du diese Notiz für den Tag wirklich löschen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final key = _dateKey(_selectedDate);
      await _storage.saveNoteText(key, '');
      await _storage.saveNoteTags(key, []);
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notiz gelöscht.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatted = Formatters.formatDateFull(_selectedDate);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2C3E50), size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _hasExistingNote ? 'Notiz bearbeiten' : 'Notizen',
          style: const TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (_hasExistingNote)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
              tooltip: 'Notiz löschen',
              onPressed: _deleteNote,
            ),
          const SizedBox(width: 8),
        ],
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date Subheading (Matching screenshot: "Heute, 22. August")
                          Text(
                            dateFormatted,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Text Input Box (Matching screenshot)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                            ),
                            child: TextField(
                              controller: _textController,
                              maxLines: 4,
                              minLines: 3,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Hier kannst du schreiben...',
                                hintStyle: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Mood & Health Tag Chips Grid (Matching screenshots)
                          Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: _availableTags.map((tag) {
                              final fullTagLabel = '${tag['emoji']} ${tag['name']}';
                              final isSelected = _selectedTags.contains(fullTagLabel);

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedTags.remove(fullTagLabel);
                                    } else {
                                      _selectedTags.add(fullTagLabel);
                                    }
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFE0F7FA)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF13B5F2)
                                          : const Color(0xFFE2E8F0),
                                      width: isSelected ? 1.8 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        tag['emoji']!,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        tag['name']!,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                          color: isSelected
                                              ? const Color(0xFF0288D1)
                                              : const Color(0xFF334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Fixed Bottom Action Button (Protected against System Navigation bar)
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 12.0, bottom: 16.0),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 8,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF13B5F2),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed: _saveNote,
                          child: const Text(
                            'Speichern',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
