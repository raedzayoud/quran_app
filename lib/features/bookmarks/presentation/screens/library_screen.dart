import 'package:flutter/material.dart';

import '../../../../core/utils/arabic_digits.dart';
import '../../../../shared/widgets/status_view.dart';
import '../../../bookmarks/domain/entities/bookmark.dart';
import '../../../bookmarks/domain/entities/page_bookmark.dart';
import '../../../bookmarks/domain/repositories/bookmarks_repository.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/presentation/models/reader_target.dart';

String _ayahReference(int surah, int ayah, String? surahName) {
  final surahLabel = surahName == null
      ? 'سورة ${toArabicIndicDigits(surah)}'
      : 'سورة $surahName';
  return '$surahLabel · آية ${toArabicIndicDigits(ayah)}';
}

String _pageReference(int page, List<SurahInfo> surahs) {
  final pageLabel = 'الصفحة ${toArabicIndicDigits(page)}';
  if (surahs.isEmpty) return pageLabel;
  final prefix = surahs.length == 1 ? 'سورة' : 'سور';
  final names = surahs.map((surah) => surah.nameArabic).join('، ');
  return '$prefix $names · $pageLabel';
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    super.key,
    required this.quranRepository,
    required this.bookmarksRepository,
    required this.notesRepository,
  });

  final QuranRepository quranRepository;
  final BookmarksRepository bookmarksRepository;
  final NotesRepository notesRepository;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('العلامات المرجعية والملاحظات'),
          bottom: TabBar(
            labelColor: colorScheme.primary,
            unselectedLabelColor: colorScheme.onSurfaceVariant,
            indicatorColor: colorScheme.primary,
            dividerColor: colorScheme.onSurface.withValues(alpha: 0.08),
            tabs: const [
              Tab(text: 'العلامات المرجعية'),
              Tab(text: 'الملاحظات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookmarksTab(
              repository: bookmarksRepository,
              quranRepository: quranRepository,
            ),
            _NotesTab(
              repository: notesRepository,
              quranRepository: quranRepository,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarksTab extends StatefulWidget {
  const _BookmarksTab({
    required this.repository,
    required this.quranRepository,
  });

  final BookmarksRepository repository;
  final QuranRepository quranRepository;

  @override
  State<_BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<_BookmarksTab> {
  late Stream<List<Bookmark>> _stream;
  late Stream<List<PageBookmark>> _pageStream;
  late Future<List<SurahInfo>> _surahsFuture;
  final Map<int, Future<List<SurahInfo>>> _pageSurahs = {};

  @override
  void initState() {
    super.initState();
    _subscribe();
    _surahsFuture = widget.quranRepository.listSurahs();
  }

  @override
  void didUpdateWidget(covariant _BookmarksTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _subscribe();
    }
    if (oldWidget.quranRepository != widget.quranRepository) {
      _surahsFuture = widget.quranRepository.listSurahs();
      _pageSurahs.clear();
    }
  }

  void _subscribe() {
    _stream = widget.repository.watchBookmarks();
    _pageStream = widget.repository.watchPageBookmarks();
  }

  Future<List<SurahInfo>> _surahsForPage(int page) {
    return _pageSurahs.putIfAbsent(
      page,
      () => widget.quranRepository.surahsForPage(page),
    );
  }

  void _reload() {
    setState(_subscribe);
  }

  Future<void> _removeBookmark(Bookmark bookmark) async {
    try {
      await widget.repository.removeBookmark(bookmark.surah, bookmark.ayah);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('تعذر حذف العلامة المرجعية.');
    }
  }

  Future<void> _removePageBookmark(PageBookmark bookmark) async {
    try {
      await widget.repository.removePageBookmark(bookmark.page);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('تعذر حذف علامة الصفحة.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SurahInfo>>(
      future: _surahsFuture,
      builder: (context, surahSnapshot) {
        final surahNames = {
          for (final surah in surahSnapshot.data ?? const <SurahInfo>[])
            surah.number: surah.nameArabic,
        };
        return StreamBuilder<List<Bookmark>>(
          stream: _stream,
          builder: (context, snapshot) {
            return StreamBuilder<List<PageBookmark>>(
              stream: _pageStream,
              builder: (context, pageSnapshot) {
                if (snapshot.hasError || pageSnapshot.hasError) {
                  return StatusView(
                    icon: Icons.error_outline,
                    title: 'تعذر تحميل العلامات المرجعية',
                    message:
                        'تعذر قراءة علاماتك المرجعية المحفوظة. يرجى المحاولة مرة أخرى.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: _reload,
                  );
                }
                final ayahLoading =
                    snapshot.connectionState != ConnectionState.active &&
                    !snapshot.hasData;
                final pageLoading =
                    pageSnapshot.connectionState != ConnectionState.active &&
                    !pageSnapshot.hasData;
                if (ayahLoading || pageLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final bookmarks = snapshot.data ?? const <Bookmark>[];
                final pageBookmarks =
                    pageSnapshot.data ?? const <PageBookmark>[];
                final entries = <({DateTime createdAt, Widget tile})>[
                  for (final bookmark in bookmarks)
                    (
                      createdAt: bookmark.createdAt,
                      tile: _LibraryTile(
                        leadingIcon: Icons.bookmark,
                        reference: _ayahReference(
                          bookmark.surah,
                          bookmark.ayah,
                          surahNames[bookmark.surah],
                        ),
                        page: bookmark.page,
                        onOpen: () => Navigator.of(context).pop(
                          ReaderTarget(
                            page: bookmark.page,
                            highlight: AyahRef(bookmark.surah, bookmark.ayah),
                          ),
                        ),
                        onDelete: () => _removeBookmark(bookmark),
                        deleteTooltip: 'حذف العلامة المرجعية',
                      ),
                    ),
                  for (final bookmark in pageBookmarks)
                    (
                      createdAt: bookmark.createdAt,
                      tile: FutureBuilder<List<SurahInfo>>(
                        key: ValueKey('page-${bookmark.page}'),
                        future: _surahsForPage(bookmark.page),
                        builder: (context, pageSurahsSnapshot) {
                          return _LibraryTile(
                            leadingIcon: Icons.bookmark,
                            reference: _pageReference(
                              bookmark.page,
                              pageSurahsSnapshot.data ?? const [],
                            ),
                            page: bookmark.page,
                            showPage: false,
                            onOpen: () => Navigator.of(
                              context,
                            ).pop(ReaderTarget(page: bookmark.page)),
                            onDelete: () => _removePageBookmark(bookmark),
                            deleteTooltip: 'حذف علامة الصفحة',
                          );
                        },
                      ),
                    ),
                ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (entries.isEmpty) {
                  return const StatusView(
                    icon: Icons.bookmark_border,
                    title: 'لا توجد علامات مرجعية بعد',
                    message:
                        'اضغط مطولًا على أي آية، أو احفظ الصفحة من أعلى المصحف، لتظهر هنا.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => entries[index].tile,
                );
              },
            );
          },
        );
      },
    );
  }
}

class _NotesTab extends StatefulWidget {
  const _NotesTab({required this.repository, required this.quranRepository});

  final NotesRepository repository;
  final QuranRepository quranRepository;

  @override
  State<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<_NotesTab> {
  late Stream<List<Note>> _stream;
  late Future<List<SurahInfo>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    _stream = widget.repository.watchNotes();
    _surahsFuture = widget.quranRepository.listSurahs();
  }

  @override
  void didUpdateWidget(covariant _NotesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _stream = widget.repository.watchNotes();
    }
    if (oldWidget.quranRepository != widget.quranRepository) {
      _surahsFuture = widget.quranRepository.listSurahs();
    }
  }

  void _reload() {
    setState(() {
      _stream = widget.repository.watchNotes();
    });
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الملاحظة؟'),
        content: const Text('ستُحذف هذه الملاحظة نهائيًا من هذا الجهاز.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.repository.deleteNote(note.surah, note.ayah);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تعذر حذف الملاحظة.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SurahInfo>>(
      future: _surahsFuture,
      builder: (context, surahSnapshot) {
        final surahNames = {
          for (final surah in surahSnapshot.data ?? const <SurahInfo>[])
            surah.number: surah.nameArabic,
        };
        return StreamBuilder<List<Note>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return StatusView(
                icon: Icons.error_outline,
                title: 'تعذر تحميل الملاحظات',
                message:
                    'تعذر قراءة ملاحظاتك المحفوظة. يرجى المحاولة مرة أخرى.',
                actionLabel: 'إعادة المحاولة',
                onAction: _reload,
              );
            }
            if (snapshot.connectionState != ConnectionState.active &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final notes = snapshot.data ?? const <Note>[];
            if (notes.isEmpty) {
              return const StatusView(
                icon: Icons.note_alt_outlined,
                title: 'لا توجد ملاحظات محفوظة',
                message: 'لا توجد ملاحظات محفوظة على هذا الجهاز.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final note = notes[index];
                return _LibraryTile(
                  leadingIcon: Icons.edit_note,
                  reference: _ayahReference(
                    note.surah,
                    note.ayah,
                    surahNames[note.surah],
                  ),
                  page: note.page,
                  noteBody: note.body,
                  onOpen: () => Navigator.of(context).pop(
                    ReaderTarget(
                      page: note.page,
                      highlight: AyahRef(note.surah, note.ayah),
                    ),
                  ),
                  onDelete: () => _deleteNote(note),
                  deleteTooltip: 'حذف الملاحظة',
                );
              },
            );
          },
        );
      },
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.leadingIcon,
    required this.reference,
    required this.page,
    required this.onOpen,
    required this.onDelete,
    required this.deleteTooltip,
    this.noteBody,
    this.showPage = true,
  });

  final IconData leadingIcon;
  final String reference;
  final int page;
  final String? noteBody;
  final bool showPage;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final String deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final noteBody = this.noteBody;

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary.withValues(alpha: 0.10),
                ),
                child: Icon(leadingIcon, size: 20, color: colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reference,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (showPage) ...[
                        const SizedBox(height: 2),
                        Text(
                          'الصفحة ${toArabicIndicDigits(page)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (noteBody != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          noteBody,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: deleteTooltip,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
