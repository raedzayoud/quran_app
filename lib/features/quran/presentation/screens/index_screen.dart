import 'package:flutter/material.dart';

import '../../../../core/utils/arabic_digits.dart';
import '../../../../shared/widgets/status_view.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/repositories/quran_repository.dart';
import '../widgets/page_jump_dialog.dart';

class IndexScreen extends StatefulWidget {
  const IndexScreen({
    super.key,
    required this.quranRepository,
    required this.currentPage,
  });

  final QuranRepository quranRepository;
  final int currentPage;

  @override
  State<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends State<IndexScreen> {
  late Future<List<SurahInfo>> _surahs;

  @override
  void initState() {
    super.initState();
    _surahs = widget.quranRepository.listSurahs();
  }

  void _retry() {
    setState(() {
      _surahs = widget.quranRepository.listSurahs();
    });
  }

  Future<void> _jumpToPage() async {
    final page = await showPageJumpDialog(
      context,
      currentPage: widget.currentPage,
    );
    if (page == null || !mounted) return;
    Navigator.of(context).pop(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرس السور'),
        actions: [
          IconButton(
            tooltip: 'الانتقال إلى صفحة',
            onPressed: _jumpToPage,
            icon: const Icon(Icons.numbers_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<SurahInfo>>(
        future: _surahs,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return StatusView(
              icon: Icons.error_outline,
              title: 'تعذر تحميل فهرس السور',
              message: 'تعذر قراءة فهرس المصحف المحلي. يرجى المحاولة مرة أخرى.',
              actionLabel: 'إعادة المحاولة',
              onAction: _retry,
            );
          }

          final surahs = snapshot.data ?? const <SurahInfo>[];
          if (surahs.isEmpty) {
            return StatusView(
              icon: Icons.menu_book_outlined,
              title: 'لا توجد سور',
              message: 'يبدو أن فهرس المصحف المحلي فارغ.',
              actionLabel: 'إعادة المحاولة',
              onAction: _retry,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: surahs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _SurahTile(
              surah: surahs[index],
              onTap: () => Navigator.of(context).pop(surahs[index].firstPage),
            ),
          );
        },
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final SurahInfo surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mutedInk = colorScheme.onSurfaceVariant;

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary.withValues(alpha: 0.10),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  toArabicIndicDigits(surah.number),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سورة ${toArabicIndicDigits(surah.number)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mutedInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      surah.nameArabic,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 21,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'آياتها ${toArabicIndicDigits(surah.ayahCount)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: mutedInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'الصفحة ${toArabicIndicDigits(surah.firstPage)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
