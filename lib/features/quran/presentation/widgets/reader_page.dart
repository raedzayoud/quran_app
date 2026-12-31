import 'dart:math' as math;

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
        const horizontalMargin = 12.0;
        const verticalMargin = 8.0;
        final availableWidth = constraints.maxWidth - horizontalMargin * 2;
        final availableHeight = constraints.maxHeight - verticalMargin * 2;
        if (availableWidth <= 0 || availableHeight <= 0) {
          return const SizedBox.shrink();
        }

        final aspect = KhattPageMetrics.pageAspectRatio;
        final contentWidthFactor = 1 - 2 * KhattPageMetrics.horizontalMargin;
        final contentHeightFactor =
            1 / aspect - 2 * KhattPageMetrics.verticalMargin;
        final width = pageNumber <= 2
            ? math.min(availableWidth, availableHeight * aspect)
            : math.min(
                availableWidth / contentWidthFactor,
                availableHeight / contentHeightFactor,
              );
        final height = width / aspect;
        final highlight = highlightedAyah;

        return ColoredBox(
          color: palette.paper,
          child: ClipRect(
            child: OverflowBox(
              minWidth: width,
              maxWidth: width,
              minHeight: height,
              maxHeight: height,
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
