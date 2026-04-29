import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:alias/models/group.dart';
import 'package:alias/models/word.dart';
import 'package:alias/resources_app/colors.dart';
import 'package:alias/services/data_service.dart';

class WordsListUi extends StatelessWidget {
  final WordGroup group;

  const WordsListUi({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(group.name, style: const TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.green,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ValueListenableBuilder(
        valueListenable: DataService.wordsBox.listenable(),
        builder: (context, Box<Word> box, _) {
          final words = box.values.where((w) => w.groupId == group.id).map((w) => w.text).toList();
          words.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          
          if (words.isEmpty) {
            return const Center(child: Text('Немає слів'));
          }

          return ListView.builder(
            itemCount: words.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Text('${index + 1}.', style: const TextStyle(color: AppColors.black54)),
                title: Text(words[index], style: const TextStyle(fontSize: 18)),
              );
            },
          );
        },
      ),
    );
  }
}
