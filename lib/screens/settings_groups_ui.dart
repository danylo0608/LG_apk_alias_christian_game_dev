import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:alias/models/group.dart';
import 'package:alias/services/data_service.dart';
import 'package:alias/resources_app/colors.dart';
import 'package:alias/screens/settings_words_ui.dart';

class SettingsGroupsUi extends StatelessWidget {
  const SettingsGroupsUi({super.key});

  void _showGroupDialog(BuildContext context, [WordGroup? group]) {
    final controller = TextEditingController(text: group?.name ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(group == null ? 'Нова група' : 'Редагувати групу'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Назва групи'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Скасувати'),
            ),
            TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  if (group == null) {
                    final newGroup = WordGroup(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                    );
                    DataService.groupsBox.put(newGroup.id, newGroup);
                  } else {
                    group.name = name;
                    group.save();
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

  void _deleteGroup(BuildContext context, WordGroup group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалення'),
        content: Text('Видалити групу "${group.name}" та всі її слова?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ні'),
          ),
          TextButton(
            onPressed: () {
              final wordsBox = DataService.wordsBox;
              final wordsToDelete = wordsBox.values
                  .where((w) => w.groupId == group.id)
                  .map((w) => w.key)
                  .toList();
              wordsBox.deleteAll(wordsToDelete);
              
              group.delete();
              Navigator.pop(context);
            },
            child: const Text('Так'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Налаштування груп', style: TextStyle(color: AppColors.white)),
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
              return ListTile(
                leading: const Icon(Icons.folder, color: AppColors.green),
                title: Text(group.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showGroupDialog(context, group),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteGroup(context, group),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsWordsUi(group: group),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showGroupDialog(context),
        backgroundColor: AppColors.green,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }
}
