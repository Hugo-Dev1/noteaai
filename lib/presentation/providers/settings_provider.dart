// ============================================================
// [Presentation Layer] Settings Provider
//
// Persists all user-configurable settings via shared_preferences so they
// survive app restarts. Exposed to the UI through a single Riverpod
// StateNotifier so every consuming widget rebuilds reactively on change.
//
// Architecture notes:
//   - Manual StateNotifier (no code-gen) keeps this file self-contained.
//     The settings state is simple enough that @riverpod code-gen would add
//     ceremony without benefit — consistent with ai_provider.dart pattern.
//   - SharedPreferences is loaded ONCE in the provider initializer and kept
//     as a private field. All updates write through _prefs immediately so
//     there is no async gap between in-memory state and persisted state.
//   - ThemeMode is stored as an int index (0=system, 1=light, 2=dark)
//     because SharedPreferences has no native enum support.
//
// Usage:
//   // Read (reactive)
//   final settings = ref.watch(settingsProvider);
//
//   // Write (from a callback, never inside build())
//   ref.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── SharedPreferences storage keys ──────────────────────────
// Centralised here to prevent typo-based bugs across the codebase.
// Prefixed with 'pref_' to distinguish from default-value constants below.

const _kPrefThemeMode       = 'settings_theme_mode';
const _kPrefBudgetLimit     = 'settings_budget_limit';
const _kPrefLanguage        = 'settings_default_language';
const _kPrefNotesToAnalyze  = 'settings_notes_to_analyze';
const _kPrefCategory        = 'settings_default_category';
const _kPrefConfirmDelete   = 'settings_confirm_delete';
const _kPrefProfileColor    = 'settings_profile_color';
const _kPrefProfileInitial  = 'settings_profile_initial';

// ── Default values ───────────────────────────────────────────
// Used on first launch before any preference is written.

const _kDefaultBudget        = 10.0;
const _kDefaultLanguage      = 'English';
const _kDefaultNotesAnalyze  = 20;
const _kDefaultCategory      = 'Personal';
const _kDefaultConfirmDelete = true;

// ── State class ──────────────────────────────────────────────

/// Immutable snapshot of all user preferences.
///
/// Immutability is enforced by final fields and a [copyWith] helper so
/// [StateNotifier] emits a new reference, triggering widget rebuilds.
class SettingsState {
  const SettingsState({
    this.themeMode          = ThemeMode.system,
    this.budgetLimit        = _kDefaultBudget,
    this.defaultLanguage    = _kDefaultLanguage,
    this.notesToAnalyze     = _kDefaultNotesAnalyze,
    this.defaultCategory    = _kDefaultCategory,
    this.confirmDelete      = _kDefaultConfirmDelete,
    this.profileColorValue  = 0xFF6750A4,
    this.profileInitial     = '?',
  });

  /// Controls the MaterialApp light / dark / system theme.
  final ThemeMode themeMode;

  /// Monthly AI cloud spend cap in USD (range: 1–20).
  final double budgetLimit;

  /// Default target language for the AI translate feature.
  final String defaultLanguage;

  /// How many recent notes are sent to Gemini for Insights (range: 5–50).
  final int notesToAnalyze;

  /// Pre-selected category when creating a new note.
  final String defaultCategory;

  /// Whether the app shows a confirmation dialog before deleting a note.
  final bool confirmDelete;

  /// The profile avatar background color stored as a raw ARGB int
  /// (equivalent to calling `color.toARGB32()`).
  /// Default is Material purple (0xFF6750A4).
  final int profileColorValue;

  /// The letter or emoji displayed inside the profile avatar. Max 2 characters.
  final String profileInitial;

  /// Convenience getter that reconstructs a [Color] from [profileColorValue].
  Color get profileColor => Color(profileColorValue);

  /// Creates a copy with only the specified fields replaced.
  SettingsState copyWith({
    ThemeMode? themeMode,
    double?    budgetLimit,
    String?    defaultLanguage,
    int?       notesToAnalyze,
    String?    defaultCategory,
    bool?      confirmDelete,
    int?       profileColorValue,
    String?    profileInitial,
  }) {
    return SettingsState(
      themeMode:         themeMode         ?? this.themeMode,
      budgetLimit:       budgetLimit       ?? this.budgetLimit,
      defaultLanguage:   defaultLanguage   ?? this.defaultLanguage,
      notesToAnalyze:    notesToAnalyze    ?? this.notesToAnalyze,
      defaultCategory:   defaultCategory   ?? this.defaultCategory,
      confirmDelete:     confirmDelete     ?? this.confirmDelete,
      profileColorValue: profileColorValue ?? this.profileColorValue,
      profileInitial:    profileInitial    ?? this.profileInitial,
    );
  }
}

// ── Notifier ─────────────────────────────────────────────────

/// Manages [SettingsState] and persists every change to [SharedPreferences].
///
/// Pattern: each setter updates the in-memory [state] first (so the UI
/// responds instantly) then writes to prefs asynchronously. The public
/// API is synchronous from the caller's perspective — no awaiting required.
class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._prefs) : super(_loadFromPrefs(_prefs));

  final SharedPreferences _prefs;

  // ── Hydration ────────────────────────────────────────────────

  /// Reads all settings from [prefs] at construction time.
  /// Returns defaults for any key that has not been written yet.
  static SettingsState _loadFromPrefs(SharedPreferences prefs) {
    final themeModeIndex = prefs.getInt(_kPrefThemeMode) ?? ThemeMode.system.index;
    return SettingsState(
      themeMode:         ThemeMode.values[themeModeIndex.clamp(0, 2)],
      budgetLimit:       prefs.getDouble(_kPrefBudgetLimit)    ?? _kDefaultBudget,
      defaultLanguage:   prefs.getString(_kPrefLanguage)       ?? _kDefaultLanguage,
      notesToAnalyze:    prefs.getInt(_kPrefNotesToAnalyze)    ?? _kDefaultNotesAnalyze,
      defaultCategory:   prefs.getString(_kPrefCategory)       ?? _kDefaultCategory,
      confirmDelete:     prefs.getBool(_kPrefConfirmDelete)    ?? _kDefaultConfirmDelete,
      profileColorValue: prefs.getInt(_kPrefProfileColor)      ?? 0xFF6750A4,
      profileInitial:    prefs.getString(_kPrefProfileInitial) ?? '?',
    );
  }

  // ── Setters ──────────────────────────────────────────────────

  /// Updates the app theme and persists the selection.
  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setInt(_kPrefThemeMode, mode.index);
  }

  /// Updates the monthly AI budget cap and persists it.
  void setBudgetLimit(double value) {
    state = state.copyWith(budgetLimit: value);
    _prefs.setDouble(_kPrefBudgetLimit, value);
  }

  /// Updates the default translation language and persists it.
  void setDefaultLanguage(String language) {
    state = state.copyWith(defaultLanguage: language);
    _prefs.setString(_kPrefLanguage, language);
  }

  /// Updates how many notes are sent to Gemini for Insights and persists it.
  void setNotesToAnalyze(int count) {
    state = state.copyWith(notesToAnalyze: count);
    _prefs.setInt(_kPrefNotesToAnalyze, count);
  }

  /// Updates the default note creation category and persists it.
  void setDefaultCategory(String category) {
    state = state.copyWith(defaultCategory: category);
    _prefs.setString(_kPrefCategory, category);
  }

  /// Toggles the delete-confirmation dialog preference and persists it.
  void setConfirmDelete(bool value) {
    state = state.copyWith(confirmDelete: value);
    _prefs.setBool(_kPrefConfirmDelete, value);
  }

  /// Updates the profile avatar background color and persists it.
  void setProfileColor(int colorValue) {
    state = state.copyWith(profileColorValue: colorValue);
    _prefs.setInt(_kPrefProfileColor, colorValue);
  }

  /// Updates the profile avatar letter/emoji initial and persists it.
  void setProfileInitial(String initial) {
    state = state.copyWith(profileInitial: initial);
    _prefs.setString(_kPrefProfileInitial, initial);
  }
}

// ── Async initializer provider ────────────────────────────────

/// Loads [SharedPreferences] once and provides it to [settingsProvider].
///
/// keepAlive: true — SharedPreferences is a cheap in-memory cache after the
/// first async disk read and should never be disposed mid-session.
final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

// ── Public provider ───────────────────────────────────────────

/// The single source of truth for all user settings.
///
/// Initialised from persisted [SharedPreferences] data. Falls back to the
/// [SettingsState] defaults when no prefs have been written yet (first launch).
///
/// Design note on the sync wrapper pattern:
/// GoRouter reads [settingsProvider] on the first frame to pick up ThemeMode
/// before any async work completes. By using a StateNotifierProvider (not an
/// AsyncNotifierProvider), the UI always gets a valid [SettingsState] — either
/// from persisted prefs or the default values — without a loading flash.
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final asyncPrefs = ref.watch(sharedPreferencesProvider);

  // SharedPreferences resolves extremely quickly (sub-frame on warm starts).
  // If the future is already resolved, use the real persisted values.
  // If not yet resolved, emit defaults — provider will rebuild once resolved.
  return asyncPrefs.when(
    data:    (prefs) => SettingsNotifier(prefs),
    loading: () => SettingsNotifier(_EmptyPrefs()),
    error:   (_, __) => SettingsNotifier(_EmptyPrefs()),
  );
});

// ── Internal fallback ─────────────────────────────────────────

/// A minimal [SharedPreferences]-compatible stub used while the real
/// SharedPreferences instance is loading (typically < 1 frame).
///
/// All reads return null (triggering defaults in [SettingsNotifier]).
/// All writes are no-ops — the real notifier will be created shortly after
/// with the actual persisted data.
class _EmptyPrefs implements SharedPreferences {
  @override int?    getInt(String key)    => null;
  @override double? getDouble(String key) => null;
  @override String? getString(String key) => null;
  @override bool?   getBool(String key)   => null;

  @override Future<bool> setInt(String key, int value)       async => true;
  @override Future<bool> setDouble(String key, double value) async => true;
  @override Future<bool> setString(String key, String value) async => true;
  @override Future<bool> setBool(String key, bool value)     async => true;

  // ── Remaining required interface members (no-ops / stubs) ──
  @override List<String>?     getStringList(String key)              => null;
  @override Future<bool>      setStringList(String k, List<String> v) async => true;
  @override bool              containsKey(String key)                => false;
  @override Set<String>       getKeys()                              => {};
  @override Object?           get(String key)                        => null;
  @override Future<bool>      remove(String key)                     async => true;
  @override Future<bool>      clear()                                async => true;
  @override Future<void>      reload()                               async {}
  @override Future<bool>      commit()                               async => true;
}

// ── Supporting constants ──────────────────────────────────────

/// Languages available for AI translation in the Settings screen.
const List<String> kSupportedLanguages = [
  'English',
  'Spanish',
];

/// Note categories shown in the "Default Category" dropdown.
/// Excludes 'All' (meta-category used only for filtering, not creation).
const List<String> kNoteCategories = [
  'Work',
  'Ideas',
  'Personal',
  'Creative',
];
