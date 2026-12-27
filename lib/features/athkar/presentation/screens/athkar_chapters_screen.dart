import 'package:flutter/material.dart';

import '../../domain/entities/athkar_entities.dart';
import '../../domain/repositories/athkar_repository.dart';
import '../widgets/athkar_async_list_view.dart';
import 'athkar_items_screen.dart';

class AthkarChaptersScreen extends StatelessWidget {
  const AthkarChaptersScreen({
    super.key,
    required this.repository,
    required this.category,
  });

  final AthkarRepository repository;
  final AthkarCategory category;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: AthkarAsyncListView<AthkarChapter>(
        load: () => repository.listChapters(category.id),
        emptyTitle: 'لا توجد فصول لهذا التصنيف',
        errorTitle: 'تعذر تحميل الفصول',
        itemBuilder: (context, chapter) => Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
              foregroundColor: colorScheme.primary,
              child: const Icon(Icons.bookmark_border_rounded),
            ),
            title: Text(chapter.name),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AthkarItemsScreen(
                    repository: repository,
                    chapter: chapter,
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
