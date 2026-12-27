enum MushafEdition { classic, modern }

enum ReaderThemeChoice { light, sepia, dark }

class ReaderPreferences {
  const ReaderPreferences({
    this.edition = MushafEdition.classic,
    this.tajweedEnabled = false,
    this.theme = ReaderThemeChoice.sepia,
  });

  final MushafEdition edition;
  final bool tajweedEnabled;
  final ReaderThemeChoice theme;

  ReaderPreferences copyWith({
    MushafEdition? edition,
    bool? tajweedEnabled,
    ReaderThemeChoice? theme,
  }) {
    return ReaderPreferences(
      edition: edition ?? this.edition,
      tajweedEnabled: tajweedEnabled ?? this.tajweedEnabled,
      theme: theme ?? this.theme,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ReaderPreferences &&
            other.edition == edition &&
            other.tajweedEnabled == tajweedEnabled &&
            other.theme == theme;
  }

  @override
  int get hashCode => Object.hash(edition, tajweedEnabled, theme);
}
