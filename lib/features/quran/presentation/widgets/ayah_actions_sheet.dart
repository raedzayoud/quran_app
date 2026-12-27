import 'package:flutter/material.dart';

import '../../../../core/utils/arabic_digits.dart';
import '../../../bookmarks/domain/repositories/bookmarks_repository.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/domain/repositories/quran_repository.dart';

class AyahActionsSheet extends StatefulWidget {
  const AyahActionsSheet({
    super.key,
    required this.surah,
    required this.ayah,
    required this.page,
    required this.quranRepository,
    required this.bookmarksRepository,
  });

  final int surah;
  final int ayah;
  final int page;
  final QuranRepository quranRepository;
  final BookmarksRepository bookmarksRepository;

  @override
  State<AyahActionsSheet> createState() => _AyahActionsSheetState();
}

class _AyahActionsSheetState extends State<AyahActionsSheet> {
  AyahInfo? _ayah;
  SurahInfo? _surah;
  bool? _bookmarked;
  bool _loading = true;
  bool _loadFailed = false;
  bool _missing = false;
  bool _busy = false;
  String? _actionError;
  String? _tafsir;
  bool _tafsirLoaded = false;
  bool _tafsirLoading = false;
  bool _tafsirLoadFailed = false;
  bool _showTafsir = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _missing = false;
      _actionError = null;
    });
    try {
      final results = await Future.wait<Object?>([
        widget.quranRepository.findAyah(widget.surah, widget.ayah),
        widget.quranRepository.findSurah(widget.surah),
        widget.bookmarksRepository.isBookmarked(widget.surah, widget.ayah),
      ]);
      if (!mounted) return;
      final ayah = results[0] as AyahInfo?;
      final surah = results[1] as SurahInfo?;
      final bookmarked = results[2] as bool;
      setState(() {
        _ayah = ayah;
        _surah = surah;
        _bookmarked = bookmarked;
        _loading = false;
        _missing = ayah == null;
        _loadFailed = ayah == null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _toggleTafsir() async {
    if (_showTafsir) {
      setState(() => _showTafsir = false);
      return;
    }
    setState(() => _showTafsir = true);
    if (_tafsirLoaded || _tafsirLoading) return;
    await _loadTafsir();
  }

  Future<void> _loadTafsir() async {
    if (_tafsirLoading) return;
    setState(() {
      _tafsirLoading = true;
      _tafsirLoadFailed = false;
    });
    try {
      final tafsir = await widget.quranRepository.tafsirForAyah(
        widget.surah,
        widget.ayah,
      );
      if (!mounted) return;
      setState(() {
        _tafsir = tafsir;
        _tafsirLoaded = true;
        _tafsirLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _tafsirLoading = false;
        _tafsirLoadFailed = true;
      });
    }
  }

  Future<void> _toggleBookmark() async {
    if (_busy || _bookmarked == null) return;
    final next = !_bookmarked!;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      if (next) {
        await widget.bookmarksRepository.saveBookmark(
          widget.surah,
          widget.ayah,
          widget.page,
        );
      } else {
        await widget.bookmarksRepository.removeBookmark(
          widget.surah,
          widget.ayah,
        );
      }
      if (!mounted) return;
      setState(() {
        _bookmarked = next;
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _actionError = 'تعذر تحديث العلامة المرجعية. يرجى المحاولة مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedInk = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _surah == null
                  ? 'سورة ${toArabicIndicDigits(widget.surah)}'
                  : 'سورة ${_surah!.nameArabic}',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'الآية ${toArabicIndicDigits(widget.ayah)} · الصفحة ${toArabicIndicDigits(widget.page)}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadFailed)
              _LoadFailure(
                message: _missing
                    ? 'هذه الآية غير متوفرة في المكتبة المحلية.'
                    : 'تعذر تحميل تفاصيل الآية.',
                onRetry: _missing ? null : _load,
              )
            else
              ..._buildAyahContent(context, theme, mutedInk),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAyahContent(
    BuildContext context,
    ThemeData theme,
    Color mutedInk,
  ) {
    final ayah = _ayah!;
    final bookmarked = _bookmarked ?? false;

    return [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            ayah.textUthmani,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 23,
              height: 2.0,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _toggleBookmark,
            style: OutlinedButton.styleFrom(
              foregroundColor: bookmarked
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.86),
              backgroundColor: bookmarked
                  ? theme.colorScheme.primary.withValues(alpha: 0.14)
                  : null,
            ),
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_border,
              size: 19,
            ),
            label: Text(bookmarked ? 'إزالة العلامة' : 'إضافة علامة'),
          ),
          OutlinedButton.icon(
            onPressed: _toggleTafsir,
            icon: Icon(
              _showTafsir ? Icons.expand_less : Icons.menu_book_outlined,
              size: 19,
            ),
            label: Text(_showTafsir ? 'إخفاء التفسير' : 'عرض التفسير'),
          ),
        ],
      ),
      if (_actionError != null) ...[
        const SizedBox(height: 10),
        Text(
          _actionError!,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ],
      if (_showTafsir) ...[
        const SizedBox(height: 16),
        _buildTafsirSection(theme, mutedInk),
      ],
      const SizedBox(height: 12),
      Text(
        'اضغط مطولًا على أي آية أثناء القراءة لإضافتها إلى العلامات المرجعية.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: mutedInk,
          height: 1.4,
        ),
      ),
    ];
  }

  Widget _buildTafsirSection(ThemeData theme, Color mutedInk) {
    if (_tafsirLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_tafsirLoadFailed) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              'تعذر تحميل التفسير.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _loadTafsir,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    final tafsir = _tafsir;
    if (tafsir == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'التفسير غير متوفر لهذه الآية.',
          style: theme.textTheme.bodyMedium?.copyWith(color: mutedInk),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 25,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'التفسير الميسر',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: theme.colorScheme.primary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              tafsir,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                height: 1.9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ],
      ),
    );
  }
}
