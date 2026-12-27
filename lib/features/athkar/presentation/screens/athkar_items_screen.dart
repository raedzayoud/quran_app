import 'package:flutter/material.dart';

import '../../domain/entities/athkar_entities.dart';
import '../../domain/repositories/athkar_repository.dart';
import '../widgets/athkar_async_list_view.dart';

class AthkarItemsScreen extends StatelessWidget {
  const AthkarItemsScreen({
    super.key,
    required this.repository,
    required this.chapter,
  });

  final AthkarRepository repository;
  final AthkarChapter chapter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(chapter.name)),
      body: AthkarAsyncListView<AthkarItem>(
        load: () => repository.listItems(chapter.id),
        emptyTitle: 'لا توجد أذكار في هذا الفصل',
        errorTitle: 'تعذر تحميل الأذكار',
        itemBuilder: (context, item) => Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SelectableText(
                  item.text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    height: 1.9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.reference.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  const SizedBox(height: 10),
                  Text(
                    item.reference,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
