import 'package:flutter/material.dart';

import '../../../../shared/widgets/status_view.dart';

class AthkarAsyncListView<T> extends StatefulWidget {
  const AthkarAsyncListView({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyTitle,
    required this.errorTitle,
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyTitle;
  final String errorTitle;

  @override
  State<AthkarAsyncListView<T>> createState() => _AthkarAsyncListViewState<T>();
}

class _AthkarAsyncListViewState<T> extends State<AthkarAsyncListView<T>> {
  late Future<List<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _reload() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return StatusView(
            icon: Icons.error_outline,
            title: widget.errorTitle,
            message: 'تعذر قراءة البيانات المحفوظة على هذا الجهاز.',
            actionLabel: 'إعادة المحاولة',
            onAction: _reload,
          );
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return StatusView(
            icon: Icons.menu_book_outlined,
            title: widget.emptyTitle,
            message: 'لم يتم العثور على بيانات لهذا القسم.',
            actionLabel: 'إعادة المحاولة',
            onAction: _reload,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) =>
              widget.itemBuilder(context, items[index]),
        );
      },
    );
  }
}
