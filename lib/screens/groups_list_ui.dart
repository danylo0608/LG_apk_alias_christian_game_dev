import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:alias/models/group.dart';
import 'package:alias/resources_app/colors.dart';
import 'package:alias/screens/words_list_ui.dart';
import 'package:alias/services/data_service.dart';

class GroupsListUi extends StatelessWidget {
  final String gamePath;

  const GroupsListUi({super.key, this.gamePath = 'alias_christian_game'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Групи слів', style: TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.green,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ValueListenableBuilder(
        valueListenable: DataService.groupsBox.listenable(),
        builder: (context, Box<WordGroup> box, _) {
          final groups = box.values.toList();
          
          if (groups.isEmpty) {
            return const Center(child: Text('Немає груп'));
          }
          
          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final wordCount = DataService.wordsBox.values.where((w) => w.groupId == group.id).length;
              
              return ListTile(
                leading: const Icon(Icons.folder, color: AppColors.green),
                title: Text(group.name),
                subtitle: Text("Слів: $wordCount"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WordsListUi(
                        group: group,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
