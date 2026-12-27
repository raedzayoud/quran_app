import 'package:flutter/material.dart';

import '../../domain/entities/athkar_entities.dart';
import '../../domain/repositories/athkar_repository.dart';
import '../widgets/athkar_async_list_view.dart';
import 'athkar_chapters_screen.dart';

class AthkarCategoriesScreen extends StatelessWidget {
  const AthkarCategoriesScreen({super.key, required this.repository});

  final AthkarRepository repository;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار')),
      body: AthkarAsyncListView<AthkarCategory>(
        load: repository.listCategories,
        emptyTitle: 'لا توجد أذكار متاحة',
        errorTitle: 'تعذر تحميل الأذكار',
        itemBuilder: (context, category) => Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
              foregroundColor: colorScheme.primary,
              child: const Icon(Icons.auto_stories_outlined),
            ),
            title: Text(category.name),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AthkarChaptersScreen(
                    repository: repository,
                    category: category,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
