/// Resolves account owner and counterparty from SMS greeting/context.
///
/// Rules:
/// - "Dear Customer" (or similar generic greetings) is NOT a person name.
/// - A real greeting name may match the registered account owner.
/// - Counterparty is extracted independently (recipient for debit, sender for credit).
/// - Never infer missing counterparty names.
class IdentityResolver {
  const IdentityResolver({
    this.profileFullName,
    this.profileNames = const [],
    this.registeredAccounts = const [],
    this.registeredPhones = const [],
  });

  /// Authenticated user's full name (from profile). Not hardcoded.
  final String? profileFullName;

  /// Known name variations (first name, nicknames, etc.).
  final List<String> profileNames;

  /// Registered masked/full account identifiers.
  final List<String> registeredAccounts;

  /// Registered phone/wallet numbers.
  final List<String> registeredPhones;

  static const _genericGreetings = {
    'customer',
    'user',
    'client',
    'valued customer',
    'dear customer',
  };

  /// Extracts the greeting name from "Dear X..." patterns.
  /// Returns null for generic greetings.
  String? extractGreetingName(String message) {
    final match = RegExp(r'^\s*Dear\s+([^,\n\r]+?)(?:,|\s+You\b|\s+you\b|\n|\r)',
            caseSensitive: false, multiLine: true)
        .firstMatch(message);
    if (match == null) return null;
    final name = match.group(1)?.trim();
    if (name == null || name.isEmpty) return null;
    if (isGenericGreeting(name)) return null;
    return name;
  }

  bool isGenericGreeting(String name) {
    final normalized = normalizeName(name);
    return _genericGreetings.contains(normalized);
  }

  /// Normalize for comparison (lowercase, collapse whitespace, remove punctuation).
  String normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Returns true if [candidate] plausibly matches the registered profile.
  /// If no profile is configured, returns null (unknown) rather than guessing.
  bool? matchesProfile(String? candidate) {
    if (candidate == null || candidate.isEmpty) return null;
    final candidates = <String>[
      if (profileFullName != null) profileFullName!,
      ...profileNames,
    ].where((n) => n.trim().isNotEmpty).toList();
    if (candidates.isEmpty) return null; // no profile to match against

    final normCandidate = normalizeName(candidate);
    if (normCandidate.isEmpty) return null;

    for (final p in candidates) {
      final normProfile = normalizeName(p);
      if (normProfile.isEmpty) continue;
      if (normProfile == normCandidate) return true;
      // Allow first-name match (greeting "Esrom" matches "Esrom Basazinaw Geda")
      final profileParts = normProfile.split(' ');
      final candidateParts = normCandidate.split(' ');
      if (candidateParts.length == 1 && profileParts.isNotEmpty && profileParts.first == candidateParts.first) {
        return true;
      }
      // Allow candidate being a subset of profile tokens
      if (candidateParts.every((t) => profileParts.contains(t))) return true;
    }
    return false;
  }

  /// Determine account owner name from SMS context.
  /// Prefers explicit "to your account ... - Name" / wallet owner; falls back to greeting.
  String? resolveAccountOwner({
    required String message,
    String? explicitOwnerFromMessage,
  }) {
    if (explicitOwnerFromMessage != null && explicitOwnerFromMessage.isNotEmpty) {
      return explicitOwnerFromMessage;
    }
    final greeting = extractGreetingName(message);
    if (greeting == null) return null;
    final match = matchesProfile(greeting);
    // If profile is known and doesn't match, don't claim it's the owner.
    if (match == false) return null;
    return greeting;
  }
}
