import 'package:flutter/material.dart';
import 'package:quran_mushaf/quran_mushaf.dart';

import '../../../../app/theme/reader_palette.dart';
import '../../domain/entities/quran_entities.dart';

class ReaderPage extends StatelessWidget {
  const ReaderPage({
    super.key,
    required this.pageNumber,
    required this.script,
    required this.tajweedEnabled,
    required this.palette,
    required this.highlightedAyah,
    required this.onLongPressAyah,
  });

  final int pageNumber;
  final MushafScript script;
  final bool tajweedEnabled;
  final ReaderPalette palette;
  final AyahRef? highlightedAyah;
  final void Function(int surah, int ayah) onLongPressAyah;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 12.0;
        const verticalPadding = 8.0;
        final availableWidth = constraints.maxWidth - horizontalPadding * 2;
        final availableHeight = constraints.maxHeight - verticalPadding * 2;
        if (availableWidth <= 0 || availableHeight <= 0) {
          return const SizedBox.shrink();
        }

        final aspect = KhattPageMetrics.pageAspectRatio;
        final width = availableWidth < availableHeight * aspect
            ? availableWidth
            : availableHeight * aspect;
        final highlight = highlightedAyah;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: palette.ink.computeLuminance() > 0.5 ? 0.28 : 0.14,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: RepaintBoundary(
                child: MushafKhattPage(
                  pageNumber: pageNumber,
                  width: width,
                  script: script,
                  inkColor: palette.ink,
                  paperColor: palette.paper,
                  accentColor: palette.accent,
                  tajweedColors: tajweedEnabled,
                  ayahHighlights: highlight == null
                      ? const []
                      : [
                          KhattAyahHighlight(
                            page: pageNumber,
                            surah: highlight.surah,
                            ayah: highlight.ayah,
                            color: palette.highlight,
                          ),
                        ],
                  onLongPressAyah: (surah, ayah, _) =>
                      onLongPressAyah(surah, ayah),
                  placeholder: Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
