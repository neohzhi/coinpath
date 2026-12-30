import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';

/// What the user agreed to, and when.
///
/// Stored as ONE JSON value under [SettingKeys.legalConsent], so completion,
/// consent, timestamp and policy version are always written together (a crash
/// can never leave "accepted" without a version). It lives in the settings table
/// and therefore survives "Reset All Data"; it is never part of a backup file.
class ConsentRecord {
  const ConsentRecord({
    this.onboardingCompleted = false,
    this.accepted = false,
    this.ageConfirmed = false,
    this.acceptedAtIso,
    this.policyVersion = 0,
  });

  /// First launch: nothing stored yet.
  static const none = ConsentRecord();

  final bool onboardingCompleted;
  final bool accepted;

  /// Self-declared confirmation that the user meets the minimum age.
  /// Only this yes is stored, never an age or birthdate.
  final bool ageConfirmed;

  /// ISO-8601, UTC.
  final String? acceptedAtIso;

  /// The [kLegalPolicyVersion] that was current when the user accepted.
  final int policyVersion;

  /// True until the user has finished the intro AND ticked the consent box.
  bool get needsOnboarding => !(onboardingCompleted && accepted);

  /// Already accepted, but the documents have changed since.
  bool get needsReconsent =>
      !needsOnboarding && policyVersion < kLegalPolicyVersion;

  DateTime? get acceptedAt =>
      acceptedAtIso == null ? null : DateTime.tryParse(acceptedAtIso!);

  Map<String, Object?> toJson() => {
    'onboardingCompleted': onboardingCompleted,
    'accepted': accepted,
    'ageConfirmed': ageConfirmed,
    'acceptedAt': acceptedAtIso,
    'policyVersion': policyVersion,
  };

  /// Never throws: anything unreadable counts as "no consent yet", which is the
  /// safe direction (the user simply sees the intro again).
  static ConsentRecord parse(String? raw) {
    if (raw == null || raw.isEmpty) return none;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return none;
      final version = json['policyVersion'];
      return ConsentRecord(
        onboardingCompleted: json['onboardingCompleted'] == true,
        accepted: json['accepted'] == true,
        ageConfirmed: json['ageConfirmed'] == true,
        acceptedAtIso: json['acceptedAt'] is String
            ? json['acceptedAt'] as String
            : null,
        policyVersion: version is int ? version : 0,
      );
    } catch (_) {
      return none;
    }
  }
}

/// Read from the database in `main()` before `runApp`, so the very first frame
/// already knows which screen to show (no flash, no spinner).
final initialConsentProvider = Provider<ConsentRecord>(
  (ref) => throw UnimplementedError(
    'Override initialConsentProvider in ProviderScope',
  ),
);

final consentProvider = NotifierProvider<ConsentController, ConsentRecord>(
  ConsentController.new,
);

class ConsentController extends Notifier<ConsentRecord> {
  @override
  ConsentRecord build() => ref.read(initialConsentProvider);

  /// Records acceptance of the current documents. [ageConfirmed] records the
  /// self-declared minimum age answer; an earlier yes is kept. The state only
  /// changes after the write succeeded; returns false (and changes nothing) if
  /// saving failed.
  Future<bool> accept({bool ageConfirmed = false}) async {
    final record = ConsentRecord(
      onboardingCompleted: true,
      accepted: true,
      ageConfirmed: state.ageConfirmed || ageConfirmed,
      acceptedAtIso: DateTime.now().toUtc().toIso8601String(),
      policyVersion: kLegalPolicyVersion,
    );
    try {
      await ref
          .read(ledgerRepositoryProvider)
          .setSetting(SettingKeys.legalConsent, jsonEncode(record.toJson()));
    } catch (_) {
      return false;
    }
    state = record;
    return true;
  }
}
