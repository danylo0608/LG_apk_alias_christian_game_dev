import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:alias/models/group.dart';
import 'package:alias/models/word.dart';

class DataService {
  static const String groupsBoxName = 'groups';
  static const String wordsBoxName = 'words';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(WordGroupAdapter());
    Hive.registerAdapter(WordAdapter());

    await Hive.openBox<WordGroup>(groupsBoxName);
    await Hive.openBox<Word>(wordsBoxName);

    await _migrateFromAssetsIfEmpty();
  }

  static Future<void> _migrateFromAssetsIfEmpty() async {
    final groupsBox = Hive.box<WordGroup>(groupsBoxName);
    final wordsBox = Hive.box<Word>(wordsBoxName);

    if (groupsBox.isEmpty) {
      const gamePath = 'alias_christian_game';
      
      try {
        final groupsJsonString = await rootBundle.loadString('assets/data/$gamePath/groups.json');
        final groupsData = json.decode(groupsJsonString);
        final groups = groupsData['groups'] as List;

        for (var g in groups) {
          final groupId = g['id'];
          final groupName = g['name'];
          final file = g['file'];

          final group = WordGroup(id: groupId, name: groupName);
          await groupsBox.put(groupId, group);

          if (file != null) {
            try {
              final wordsJsonString = await rootBundle.loadString('assets/data/$gamePath/$file');
              final wordsData = json.decode(wordsJsonString);
              final wordsList = wordsData['words'] as List;

              for (var w in wordsList) {
                final word = Word(
                  id: DateTime.now().microsecondsSinceEpoch.toString() + wordsBox.length.toString(),
                  text: w.toString(),
                  groupId: groupId,
                );
                await wordsBox.add(word);
              }
            } catch (e) {
              // Ignore if file doesn't exist or is unparseable
            }
          }
        }
      } catch (e) {
        // Error reading groups.json
      }
    }
  }

  static Box<WordGroup> get groupsBox => Hive.box<WordGroup>(groupsBoxName);
  static Box<Word> get wordsBox => Hive.box<Word>(wordsBoxName);
}
