import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:alias/models/group.dart';
import 'package:alias/models/word.dart';
import 'package:alias/services/data_service.dart';
import 'package:alias/resources_app/colors.dart';

class SettingsWordsUi extends StatefulWidget {
  final WordGroup group;

  const SettingsWordsUi({super.key, required this.group});

  @override
  State<SettingsWordsUi> createState() => _SettingsWordsUiState();
}

class _SettingsWordsUiState extends State<SettingsWordsUi> {
  final Set<dynamic> _selectedWordKeys = {};

  void _showWordDialog([Word? word]) {
    final controller = TextEditingController(text: word?.text ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(word == null ? 'Додати слова' : 'Редагувати слово'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: word == null ? 'Слова через кому' : 'Слово',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Скасувати'),
            ),
            TextButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  if (word == null) {
                    final newWordsText = text.split(',');
                    for (var w in newWordsText) {
                      final cleanWord = w.trim();
                      if (cleanWord.isNotEmpty) {
                        final newWord = Word(
                          id: DateTime.now().microsecondsSinceEpoch.toString() + DataService.wordsBox.length.toString(),
                          text: cleanWord,
                          groupId: widget.group.id,
                        );
                        DataService.wordsBox.add(newWord);
                      }
                    }
                  } else {
                    word.text = text;
                    word.save();
                  }
                  Navigator.pop(context);
                }
              },
              child: const Text('Зберегти'),
            ),
          ],
        );
      },
    );
  }

  void _deleteSelected() {
    if (_selectedWordKeys.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалення'),
        content: Text('Видалити вибраних слів: ${_selectedWordKeys.length}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ні'),
          ),
          TextButton(
            onPressed: () {
              DataService.wordsBox.deleteAll(_selectedWordKeys);
              setState(() {
                _selectedWordKeys.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('Так'),
          ),
        ],
      ),
    );
  }

  void _copySelected(List<Word> allWords) {
    if (_selectedWordKeys.isEmpty) return;

    final wordsToCopy = allWords
        .where((w) => _selectedWordKeys.contains(w.key))
        .map((w) => w.text)
        .join(', ');

    Clipboard.setData(ClipboardData(text: wordsToCopy)).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Слова скопійовано!')),
        );
      }
    });
    
    setState(() {
      _selectedWordKeys.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DataService.wordsBox.listenable(),
      builder: (context, Box<Word> box, _) {
        final words = box.values.where((w) => w.groupId == widget.group.id).toList();
        words.sort((a, b) => a.text.toLowerCase().compareTo(b.text.toLowerCase()));

        final allSelected = words.isNotEmpty && _selectedWordKeys.length == words.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.group.name, style: const TextStyle(color: AppColors.white)),
            backgroundColor: AppColors.green,
            iconTheme: const IconThemeData(color: AppColors.white),
            actions: [
              if (words.isNotEmpty)
                IconButton(
                  icon: Icon(
                    allSelected ? Icons.deselect : Icons.select_all,
                  ),
                  tooltip: allSelected ? 'Зняти виділення' : 'Вибрати всі',
                  onPressed: () {
                    setState(() {
                      if (allSelected) {
                        _selectedWordKeys.clear();
                      } else {
                        _selectedWordKeys.addAll(words.map((w) => w.key));
                      }
                    });
                  },
                ),
              if (_selectedWordKeys.isNotEmpty) ...[
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Копіювати',
                  onPressed: () => _copySelected(words),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Видалити',
                  onPressed: _deleteSelected,
                ),
              ]
            ],
          ),
          body: words.isEmpty
              ? const Center(child: Text('Немає слів'))
              : ListView.builder(
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    final isSelected = _selectedWordKeys.contains(word.key);

                    return ListTile(
                      leading: Checkbox(
                        value: isSelected,
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              _selectedWordKeys.add(word.key);
                            } else {
                              _selectedWordKeys.remove(word.key);
                            }
                          });
                        },
                      ),
                      title: Text(word.text, style: const TextStyle(fontSize: 18)),
                      onTap: () => _showWordDialog(word),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showWordDialog(),
            backgroundColor: AppColors.green,
            child: const Icon(Icons.add, color: AppColors.white),
          ),
        );
      },
    );
  }
}
