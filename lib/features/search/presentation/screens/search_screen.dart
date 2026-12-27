import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/utils/arabic_digits.dart';
import '../../../../shared/widgets/status_view.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/presentation/models/reader_target.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.quranRepository});

  final QuranRepository quranRepository;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const int _resultLimit = 100;
  static const Duration _debounceDuration = Duration(milliseconds: 350);

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  int _requestId = 0;
  bool _searching = false;
  bool _hasSearched = false;
  bool _failed = false;
  List<AyahInfo> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _requestId++;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _resetSearch();
      return;
    }
    _debounce = Timer(_debounceDuration, () => _search(trimmed));
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _search(trimmed);
  }

  Future<void> _search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      return;
    }
    final requestId = ++_requestId;

    setState(() {
      _searching = true;
      _failed = false;
    });

    try {
      final results = await widget.quranRepository.searchAyahs(
        query,
        limit: _resultLimit,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = results;
        _searching = false;
        _hasSearched = true;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = const [];
        _searching = false;
        _hasSearched = true;
        _failed = true;
      });
    }
  }

  void _resetSearch() {
    _debounce?.cancel();
    _requestId++;
    if (_controller.text.isEmpty && !_searching && !_hasSearched && !_failed) {
      return;
    }
    setState(() {
      _results = const [];
      _searching = false;
      _hasSearched = false;
      _failed = false;
    });
  }

  void _clear() {
    _debounce?.cancel();
    _requestId++;
    _controller.clear();
    _focusNode.requestFocus();
    setState(() {
      _results = const [];
      _searching = false;
      _hasSearched = false;
      _failed = false;
    });
  }

  void _retry() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      _resetSearch();
      return;
    }
    _debounce?.cancel();
    _search(query);
  }

  void _openAyah(AyahInfo ayah) {
    Navigator.of(context).pop(
      ReaderTarget(
        page: ayah.firstPage,
        highlight: AyahRef(ayah.surah, ayah.ayah),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: _onChanged,
                    onSubmitted: _onSubmitted,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'الرحمن الرحيم',
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            tooltip: 'مسح البحث',
                            onPressed: _clear,
                            icon: const Icon(Icons.close),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'ابحث في النص العربي لجميع الآيات البالغ عددها ٦٢٣٦ آية. يتم تجاهل التشكيل واختلافات الحروف الشائعة.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, theme)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
    if (_failed) {
      return StatusView(
        icon: Icons.error_outline,
        title: 'تعذر إكمال البحث',
        message: 'تعذر قراءة فهرس المصحف المحلي. يرجى المحاولة مرة أخرى.',
        actionLabel: 'إعادة المحاولة',
        onAction: _retry,
      );
    }

    if (!_hasSearched && !_searching) {
      return const StatusView(
        icon: Icons.search,
        title: 'ابحث في القرآن',
        message: 'اكتب كلمات عربية في الأعلى للعثور على كل آية تحتوي عليها.',
      );
    }

    if (_searching && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_searching && _results.isEmpty) {
      return const StatusView(
        icon: Icons.search_off,
        title: 'لا توجد نتائج',
        message:
            'جرّب كلمات أقل أو مختلفة. يتم تجاهل التشكيل واختلافات الحروف الشائعة.',
      );
    }

    final resultCount = toArabicIndicDigits(_results.length);

    return Column(
      children: [
        if (_searching) const LinearProgressIndicator(minHeight: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _results.length >= _resultLimit
                  ? 'أول $resultCount نتيجة'
                  : 'عدد النتائج: $resultCount',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: _results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ayah = _results[index];
              return _SearchResultTile(
                ayah: ayah,
                onTap: () => _openAyah(ayah),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.ayah, required this.onTap});

  final AyahInfo ayah;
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
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${toArabicIndicDigits(ayah.surah)}:${toArabicIndicDigits(ayah.ayah)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'الصفحة ${toArabicIndicDigits(ayah.firstPage)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: mutedInk,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_left_rounded, size: 20, color: mutedInk),
                ],
              ),
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  ayah.textUthmani,
                  textAlign: TextAlign.right,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 20,
                    height: 1.9,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
