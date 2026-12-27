import 'dart:async';

import 'package:flutter/material.dart';
import 'package:quran_mushaf/quran_mushaf.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../app/theme/reader_palette.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../bookmarks/domain/entities/page_bookmark.dart';
import '../../../bookmarks/presentation/screens/library_screen.dart';
import '../../../settings/domain/entities/reader_preferences.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../domain/entities/quran_entities.dart';
import 'index_screen.dart';
import '../models/reader_target.dart';
import '../widgets/ayah_actions_sheet.dart';
import '../widgets/page_jump_dialog.dart';
import '../widgets/reader_page.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.dependencies,
    required this.preferences,
    required this.initialPage,
    required this.onPreferencesChanged,
    this.initialHighlight,
  });

  final AppDependencies dependencies;
  final ReaderPreferences preferences;
  final int initialPage;
  final Future<void> Function(ReaderPreferences) onPreferencesChanged;
  final AyahRef? initialHighlight;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _pageController;
  late ReaderPreferences _preferences;
  late int _currentPage;
  AyahRef? _highlight;
  int? _highlightPage;
  Timer? _progressDebounce;
  bool _reportedProgressFailure = false;
  bool _skipNextPopSave = false;
  StreamSubscription<List<PageBookmark>>? _pageBookmarksSubscription;
  Set<int> _bookmarkedPages = {};
  bool _pageBookmarkBusy = false;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences;
    _currentPage = widget.initialPage
        .clamp(1, MadinaPageData.totalPages)
        .toInt();
    _highlight = widget.initialHighlight;
    _highlightPage = _highlight == null ? null : _currentPage;
    _pageController = PageController(initialPage: _currentPage - 1);
    _pageBookmarksSubscription = widget.dependencies.bookmarksRepository
        .watchPageBookmarks()
        .listen(
          (bookmarks) {
            if (!mounted) return;
            setState(() {
              _bookmarkedPages = {
                for (final bookmark in bookmarks) bookmark.page,
              };
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            _showSnackBar('تعذر تحميل حالة حفظ الصفحات.');
          },
        );
  }

  @override
  void dispose() {
    _progressDebounce?.cancel();
    _pageBookmarksSubscription?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 64),
        ),
      );
  }

  MushafScript get _script {
    return switch (_preferences.edition) {
      MushafEdition.classic => MushafScript.classic1405h,
      MushafEdition.modern => MushafScript.modern1421h,
    };
  }

  void _openTarget(ReaderTarget target) {
    final page = target.page.clamp(1, MadinaPageData.totalPages).toInt();
    final highlight = target.highlight;
    if (page == _currentPage && highlight == null && _highlight == null) return;
    final pageChanged = page != _currentPage;

    setState(() {
      _currentPage = page;
      _highlight = highlight;
      _highlightPage = highlight == null ? null : page;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(page - 1);
    }
    if (pageChanged) {
      _scheduleProgressSave(page);
    }
  }

  void _onPageChanged(int index) {
    final page = index + 1;
    final clearHighlight = _highlightPage != null && _highlightPage != page;
    setState(() {
      _currentPage = page;
      if (clearHighlight) {
        _highlight = null;
        _highlightPage = null;
      }
    });
    _scheduleProgressSave(page);
  }

  // shortcut: progress writes are debounced 450ms; flush on lifecycle pause if app-state support is added.
  void _scheduleProgressSave(int page) {
    _progressDebounce?.cancel();
    _progressDebounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(_persistProgress(page));
    });
  }

  Future<void> _persistProgress(int page) async {
    try {
      await widget.dependencies.readingProgressRepository.saveLastPage(page);
      _reportedProgressFailure = false;
    } catch (_) {
      if (!mounted || _reportedProgressFailure) return;
      _reportedProgressFailure = true;
      _showSnackBar('تعذر حفظ موضع القراءة.');
    }
  }

  Future<void> _leaveReader() async {
    _progressDebounce?.cancel();
    await _persistProgress(_currentPage);
    if (!mounted) return;
    _skipNextPopSave = true;
    Navigator.of(context).pop();
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (!didPop) return;
    if (_skipNextPopSave) {
      _skipNextPopSave = false;
      return;
    }
    _progressDebounce?.cancel();
    unawaited(_persistProgress(_currentPage));
  }

  Future<void> _togglePageBookmark() async {
    if (_pageBookmarkBusy) return;
    final page = _currentPage;
    final wasSaved = _bookmarkedPages.contains(page);
    setState(() => _pageBookmarkBusy = true);
    try {
      if (wasSaved) {
        await widget.dependencies.bookmarksRepository.removePageBookmark(page);
      } else {
        await widget.dependencies.bookmarksRepository.savePageBookmark(page);
      }
      if (!mounted) return;
      final next = {..._bookmarkedPages};
      if (wasSaved) {
        next.remove(page);
      } else {
        next.add(page);
      }
      setState(() {
        _bookmarkedPages = next;
        _pageBookmarkBusy = false;
      });
      _showSnackBar(
        wasSaved ? 'تمت إزالة الصفحة من المحفوظات.' : 'تم حفظ الصفحة.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _pageBookmarkBusy = false);
      _showSnackBar('تعذر تحديث حفظ الصفحة. يرجى المحاولة مرة أخرى.');
    }
  }

  Future<void> _openIndex() async {
    final page = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => IndexScreen(
          quranRepository: widget.dependencies.quranRepository,
          currentPage: _currentPage,
        ),
      ),
    );
    if (page == null || !mounted) return;
    _openTarget(ReaderTarget(page: page));
  }

  Future<void> _openLibrary() async {
    final target = await Navigator.of(context).push<ReaderTarget>(
      MaterialPageRoute(
        builder: (_) => LibraryScreen(
          quranRepository: widget.dependencies.quranRepository,
          bookmarksRepository: widget.dependencies.bookmarksRepository,
          notesRepository: widget.dependencies.notesRepository,
        ),
      ),
    );
    if (target == null || !mounted) return;
    _openTarget(target);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          preferences: _preferences,
          onSave: (next) async {
            await widget.onPreferencesChanged(next);
            if (!mounted) return;
            setState(() {
              _preferences = next;
            });
          },
        ),
      ),
    );
  }

  Future<void> _openPageJump() async {
    final page = await showPageJumpDialog(context, currentPage: _currentPage);
    if (page == null || !mounted) return;
    _openTarget(ReaderTarget(page: page));
  }

  void _onAyahLongPress(int surah, int ayah) {
    final page = _currentPage;
    setState(() {
      _highlight = AyahRef(surah, ayah);
      _highlightPage = page;
    });
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => AyahActionsSheet(
          surah: surah,
          ayah: ayah,
          page: page,
          quranRepository: widget.dependencies.quranRepository,
          bookmarksRepository: widget.dependencies.bookmarksRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ReaderPalette.fromChoice(_preferences.theme);
    final mutedInk = palette.ink.withValues(alpha: 0.62);
    final pageBookmarked = _bookmarkedPages.contains(_currentPage);

    return PopScope<void>(
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (Navigator.of(context).canPop())
                          IconButton(
                            tooltip: 'العودة إلى الرئيسية',
                            onPressed: _leaveReader,
                            icon: const Icon(Icons.arrow_back),
                            color: palette.ink,
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'المصحف',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.ink,
                                    fontSize: 23,
                                    height: 1.15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'المصحف المدني',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: mutedInk,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _ReaderHeaderAction(
                            label: 'فهرس السور',
                            icon: Icons.menu_book_outlined,
                            onTap: _openIndex,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ReaderHeaderAction(
                            label: pageBookmarked
                                ? 'إزالة الحفظ'
                                : 'حفظ الصفحة',
                            icon: pageBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            selected: pageBookmarked,
                            busy: _pageBookmarkBusy,
                            onTap: _pageBookmarkBusy
                                ? null
                                : _togglePageBookmark,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ReaderHeaderAction(
                            label: 'المحفوظات',
                            tooltip: 'العلامات المرجعية والملاحظات',
                            icon: Icons.bookmarks_outlined,
                            onTap: _openLibrary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ReaderHeaderAction(
                            label: 'الإعدادات',
                            icon: Icons.tune,
                            onTap: _openSettings,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: MadinaPageData.totalPages,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final pageNumber = index + 1;
                      return ReaderPage(
                        pageNumber: pageNumber,
                        script: _script,
                        tajweedEnabled: _preferences.tajweedEnabled,
                        palette: palette,
                        highlightedAyah: _highlightPage == pageNumber
                            ? _highlight
                            : null,
                        onLongPressAyah: _onAyahLongPress,
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'الصفحة السابقة',
                        onPressed: _currentPage > 1
                            ? () => _openTarget(
                                ReaderTarget(page: _currentPage - 1),
                              )
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                      Expanded(
                        child: Center(
                          child: Tooltip(
                            message: 'الانتقال إلى صفحة',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: _openPageJump,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 9,
                                ),
                                child: Semantics(
                                  button: true,
                                  label:
                                      'الصفحة ${toArabicIndicDigits(_currentPage)} من ${toArabicIndicDigits(MadinaPageData.totalPages)}. اضغط للانتقال إلى صفحة.',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'الصفحة ${toArabicIndicDigits(_currentPage)} من ${toArabicIndicDigits(MadinaPageData.totalPages)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: mutedInk,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Icon(
                                        Icons.unfold_more_rounded,
                                        size: 15,
                                        color: mutedInk,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'الصفحة التالية',
                        onPressed: _currentPage < MadinaPageData.totalPages
                            ? () => _openTarget(
                                ReaderTarget(page: _currentPage + 1),
                              )
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                    ],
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

class _ReaderHeaderAction extends StatelessWidget {
  const _ReaderHeaderAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.selected = false,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool selected;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = onTap == null
        ? colorScheme.onSurface.withValues(alpha: 0.38)
        : selected
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.78);

    return Tooltip(
      message: tooltip ?? label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip ?? label,
        excludeSemantics: true,
        child: Material(
          color: selected
              ? colorScheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (busy)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                    else
                      Icon(icon, size: 20, color: foreground),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
