import 'dart:convert' show utf8;

import 'package:flutter/foundation.dart'
    show
        ErrorDescription,
        FlutterError,
        FlutterErrorDetails,
        LicenseEntry,
        LicenseEntryWithLineBreaks,
        LicenseParagraph,
        LicenseRegistry,
        visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/l10n/locale_config.dart';

final RegExp _licenseHeading = RegExp(
  r'^(apache license|version\s*\d|mit license|bsd\b|gnu\b|the (mit|bsd|apache)|'
  r'copyright|licen[sc]e\b|permission is)',
  caseSensitive: false,
);

bool _fontLicensesRegistered = false;

Future<String> _loadUtf8Asset(String path) async {
  final data = await rootBundle.load(path);
  return utf8.decode(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

const _bundledFontLicenses = <(String, String)>[
  ('Noto Sans', 'assets/fonts/OFL-NotoSans.txt'),
  ('Droid Sans Fallback', 'assets/fonts/LICENSE-DroidSansFallback.txt'),
];

/// Registers bundled font licence files in `assets/fonts/` with Flutter's
/// [LicenseRegistry]. Safe to call more than once.
void registerBundledFontLicenses() {
  if (_fontLicensesRegistered) return;
  _fontLicensesRegistered = true;
  LicenseRegistry.addLicense(() async* {
    for (final (name, path) in _bundledFontLicenses) {
      // One unreadable file must not hide every other licence.
      try {
        final text = await _loadUtf8Asset(path);
        yield LicenseEntryWithLineBreaks(<String>[name], text);
      } catch (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'coinpath',
            context: ErrorDescription('while loading the $name font licence'),
          ),
        );
      }
    }
  });
}

/// Some bundled license files list lines of their own header ("Apache License",
/// "Version 2.0, January 2004", a URL, a markdown heading) or an empty line where
/// a package name should be. Those are not packages and must not become rows.
@visibleForTesting
bool isPlausiblePackageName(String name) {
  if (name.isEmpty || name.length > 64) return false;
  if (name.startsWith('#') || name.contains('://') || name.contains(',')) {
    return false;
  }
  return !_licenseHeading.hasMatch(name);
}

/// Licenses grouped by package, A to Z. An entry that names no real package is
/// kept under "other" so that no license text is ever dropped.
@visibleForTesting
class GroupedLicenses {
  const GroupedLicenses(this.byPackage, this.other);

  final Map<String, List<LicenseEntry>> byPackage;
  final List<LicenseEntry> other;
}

@visibleForTesting
GroupedLicenses groupLicenses(Iterable<LicenseEntry> entries) {
  final byPackage = <String, List<LicenseEntry>>{};
  final other = <LicenseEntry>[];

  for (final entry in entries) {
    final names = <String>{
      for (final p in entry.packages)
        if (isPlausiblePackageName(p.replaceAll(RegExp(r'\s+'), ' ').trim()))
          p.replaceAll(RegExp(r'\s+'), ' ').trim(),
    };
    if (names.isEmpty) {
      other.add(entry);
      continue;
    }
    for (final name in names) {
      (byPackage[name] ??= <LicenseEntry>[]).add(entry);
    }
  }

  final sorted = byPackage.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return GroupedLicenses({for (final n in sorted) n: byPackage[n]!}, other);
}

/// Open-source notices. Lists every package in Flutter's [LicenseRegistry] and
/// shows its full license text on tap.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late Future<GroupedLicenses> _future = _load();

  static Future<GroupedLicenses> _load() async {
    final entries = <LicenseEntry>[];
    await for (final entry in LicenseRegistry.licenses) {
      entries.add(entry);
    }
    return groupLicenses(entries);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.licensesTitle)),
      body: FutureBuilder<GroupedLicenses>(
        future: _future,
        builder: (context, snapshot) {
          // A retry keeps the previous error until the new load ends, so
          // the connection state is checked first.
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: Semantics(
                liveRegion: true,
                child: CircularProgressIndicator(
                  semanticsLabel: l10n.commonLoading,
                ),
              ),
            );
          }
          final data = snapshot.data;
          if (snapshot.hasError ||
              data == null ||
              (data.byPackage.isEmpty && data.other.isEmpty)) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 44,
                      color: scheme.error,
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.licensesLoadError,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => setState(() {
                        _future = _load();
                      }),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.bootstrapRetry),
                    ),
                  ],
                ),
              ),
            );
          }
          final rows = <(String, List<LicenseEntry>)>[
            for (final e in data.byPackage.entries) (e.key, e.value),
            if (data.other.isNotEmpty) (l10n.licensesOtherGroup, data.other),
          ];
          return ListView.separated(
            padding: context.scrollPadding(horizontal: 8, top: 8, bottom: 24),
            itemCount: rows.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: scheme.outlineVariant.withValues(alpha: 0.25),
            ),
            itemBuilder: (context, i) {
              final (title, entries) = rows[i];
              return ListTile(
                title: Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
                onTap: () => context.pushPage<void>(
                  _LicenseDetailScreen(package: title, entries: entries),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LicenseDetailScreen extends StatelessWidget {
  const _LicenseDetailScreen({required this.package, required this.entries});

  final String package;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodySmall?.copyWith(
      height: 1.45,
      color: scheme.onSurfaceVariant,
    );

    final items = <LicenseParagraph?>[];
    for (var i = 0; i < entries.length; i++) {
      if (i > 0) items.add(null);
      items.addAll(entries[i].paragraphs);
    }

    return Scaffold(
      appBar: AppBar(title: Text(package)),
      body: SelectionArea(
        child: ListView.builder(
          padding: context.scrollPadding(horizontal: 20, top: 16, bottom: 32),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final p = items[index];
            if (p == null) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
              );
            }
            final centered = p.indent == LicenseParagraph.centeredIndent;
            return Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: 8,
                start: centered ? 0 : p.indent * 12.0,
              ),
              child: Text(
                p.text,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: centered
                    ? style?.copyWith(fontWeight: FontWeight.w600)
                    : style,
              ),
            );
          },
        ),
      ),
    );
  }
}
