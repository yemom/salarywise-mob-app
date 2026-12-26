import 'sms_parser.dart';

/// Dedicated parser for Awash Bank / AwashPay interbank transfer SMS notifications.
///
/// Provider identification requires BOTH:
/// 1) a verified Awash sender identifier (exact/normalized allowlist), and
/// 2) a provider-specific message template match.
///
/// This prevents false positives from spoofed sender display names that merely
/// contain "Awash", and prevents accepting arbitrary messages that only look
/// similar.
class AwashBankParser implements FinancialSmsParser {
  AwashBankParser();

  @override
  String get providerId => 'awash_bank';

  @override
  String get displayName => 'Awash Bank / AwashPay';

  /// Verified sender identifiers observed/accepted for Awash notifications.
  /// Kept as an explicit allowlist (normalized). Do NOT match by substring.
  static const Set<String> _verifiedSenderIds = {
    'awashbank',
    'awash bank',
    'awash',
    'awashpay',
  };

  @override
  List<String> get senderIdentifiers => const ['AwashBank', 'Awash', 'AwashPay'];

  @override
  Set<SmsTransactionType> get supportedTransactionTypes =>
      const {SmsTransactionType.moneyTransfer};

  @override
  String get currency => 'ETB';

  @override
  double get minConfidence => 0.80;

  // Template markers used for provider-specific matching.
  static final RegExp _templateAnchor = RegExp(
    r'dear\s+customer[,\s]+you\s+have\s+transferred\s+to\s+other\s+bank\b',
    caseSensitive: false,
  );

  static final RegExp _amountPattern = RegExp(
    r'transferred\s+to\s+other\s+bank\s+ETB\s*([\d,]+(?:\.\d{1,2})?)\b',
    caseSensitive: false,
  );

  static final RegExp _recipientPattern = RegExp(
    r'\bTo\s+([A-Za-z0-9*]+)\s*\(([^)]+)\)',
    caseSensitive: false,
  );

  static final RegExp _destinationBankPattern = RegExp(
    r'\bIn\s+([A-Za-z][A-Za-z\s.&-]+?)\s+with\s+charge\s+of\b',
    caseSensitive: false,
  );

  static final RegExp _chargePattern = RegExp(
    r'\bwith\s+charge\s+of\s+([\d,]+(?:\.\d{1,2})?)\b',
    caseSensitive: false,
  );
  static final RegExp _vatPattern = RegExp(
    r'\bVAT\s*:\s*([\d,]+(?:\.\d{1,2})?)\b',
    caseSensitive: false,
  );
  static final RegExp _edrrfPattern = RegExp(
    r'\bEDRRF\s*([\d,]+(?:\.\d{1,2})?)\b',
    caseSensitive: false,
  );
  static final RegExp _balancePattern = RegExp(
    r'\b(?:Your\s+)?available\s+Balance\s+is\s+ETB\s*([\d,]+(?:\.\d{1,2})?)\b',
    caseSensitive: false,
  );
  static final RegExp _receiptUrlPattern = RegExp(
    r'\bReceipt\s+Link\s*:\s*(https?://\S+)',
    caseSensitive: false,
  );
  static final RegExp _referencePattern = RegExp(
    r'\b(?:transaction\s*(?:no|number|ref(?:erence)?)|Ref(?:erence)?\s*(?:no|number)?)\s*[:#]?\s*([A-Za-z0-9-]{4,})\b',
    caseSensitive: false,
  );

  static String _normalizeSender(String sender) {
    return sender.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool isVerifiedSender(String sender) {
    final normalized = _normalizeSender(sender);
    // Exact match against allowlist only. Never "contains('awash')".
    return _verifiedSenderIds.contains(normalized);
  }

  @override
  bool supports(String sender, String message) {
    if (!isVerifiedSender(sender)) return false;
    return _templateAnchor.hasMatch(message) && _amountPattern.hasMatch(message);
  }

  @override
  ParsedSmsTransaction? parse(String sender, String message,
      {DateTime? receivedAt}) {
    if (!isVerifiedSender(sender)) return null;
    if (!_templateAnchor.hasMatch(message)) return null;

    final amountMatch = _amountPattern.firstMatch(message);
    if (amountMatch == null) return null;
    final amountMinor = AmountParser.parseMinor(amountMatch.group(1)!);
    if (amountMinor == null || amountMinor <= 0) return null;

    final recipientMatch = _recipientPattern.firstMatch(message);
    final destinationAccount = recipientMatch?.group(1)?.trim();
    final recipientName = recipientMatch?.group(2)?.trim();

    final destinationBankRaw = _destinationBankPattern.firstMatch(message)?.group(1)?.trim();
    final destinationBank = _normalizeDestinationBank(destinationBankRaw);

    final chargeMinor = _parseAmount(_chargePattern, message);
    final vatMinor = _parseAmount(_vatPattern, message);
    final edrrfMinor = _parseAmount(_edrrfPattern, message);
    final balanceMinor = _parseAmount(_balancePattern, message);
    final receiptUrl = _receiptUrlPattern
        .firstMatch(message)
        ?.group(1)
        ?.trim()
        .replaceAll(RegExp(r'[)\].,;]+$'), '');
    final reference = _extractReference(message);

    // Fees: store components separately; total_fees = charge + VAT + EDRRF.
    final totalFeesMinor = (chargeMinor ?? 0) + (vatMinor ?? 0) + (edrrfMinor ?? 0);
    final hasAnyFee = chargeMinor != null || vatMinor != null || edrrfMinor != null;
    final totalDebitMinor = amountMinor + totalFeesMinor;

    // Confidence: verified sender + template + amount are strong signals.
    var confidence = 0.72;
    confidence += 0.08; // verified sender allowlist
    if (destinationAccount != null && destinationAccount.isNotEmpty) confidence += 0.04;
    if (recipientName != null && recipientName.isNotEmpty) confidence += 0.03;
    if (destinationBank != null) confidence += 0.03;
    if (balanceMinor != null) confidence += 0.05;
    if (hasAnyFee) confidence += 0.03;
    if (reference != null) confidence += 0.02;
    confidence = confidence.clamp(0.0, 1.0);

    final validationIssues = <String>[];
    if (destinationAccount == null || destinationAccount.isEmpty) {
      validationIssues.add('missing_destination_account');
    }
    if (recipientName == null || recipientName.isEmpty) {
      validationIssues.add('missing_recipient');
    }
    if (destinationBankRaw != null && destinationBank == null) {
      validationIssues.add('unrecognized_destination_bank');
    }
    if (chargeMinor == null) {
      validationIssues.add('missing_charge');
    }
    // VAT/EDRRF may be absent for some transactions; keep components nullable.
    if (vatMinor == null) {
      validationIssues.add('missing_vat');
    }
    if (edrrfMinor == null) {
      validationIssues.add('missing_edrrf');
    }
    if (balanceMinor == null) {
      validationIssues.add('missing_available_balance');
    }

    final status = validationIssues.contains('missing_destination_account') ||
            validationIssues.contains('missing_recipient')
        ? 'needs_review'
        : 'valid';

    final maskedRecipient = maskName(recipientName);
    final maskedAccount = maskAccount(destinationAccount);

    return ParsedSmsTransaction(
      provider: 'AWASH_BANK',
      notificationFormat: 'AWASH_AWASHPAY_INTERBANK_TRANSFER',
      senderId: sender.trim(),
      transactionReference: reference,
      amountMinor: amountMinor,
      currency: currency,
      direction: SmsTransactionDirection.debit,
      type: SmsTransactionType.moneyTransfer,
      transactionDate: receivedAt ?? DateTime.now(),
      receivedAt: receivedAt,
      destinationAccount: maskedAccount,
      counterpartyName: maskedRecipient,
      counterpartyAccount: maskedAccount,
      merchant: maskedRecipient,
      maskedAccount: maskedAccount,
      description: _buildDescription(
        destinationBank: destinationBank ?? destinationBankRaw,
        maskedRecipient: maskedRecipient,
      ),
      feeMinor: chargeMinor,
      vatAmountMinor: vatMinor,
      additionalFeesMinor: edrrfMinor,
      totalDeductedMinor: totalDebitMinor,
      availableBalanceMinor: balanceMinor,
      receiptUrl: receiptUrl,
      destinationBank: destinationBank ?? destinationBankRaw,
      channel: 'AWASHPAY',
      totalFeesMinor: hasAnyFee ? totalFeesMinor : null,
      validationStatus: status,
      // Do not retain full raw SMS by default (privacy/minimum necessary).
      rawMessage: null,
      confidence: confidence,
    );
  }

  @override
  bool validate(ParsedSmsTransaction transaction) {
    if (transaction.provider != 'AWASH_BANK') return false;
    if (transaction.direction != SmsTransactionDirection.debit) return false;
    if (transaction.amountMinor <= 0) return false;
    if (transaction.currency != 'ETB') return false;

    final fee = transaction.feeMinor ?? 0;
    final vat = transaction.vatAmountMinor ?? 0;
    final edrrf = transaction.additionalFeesMinor ?? 0;
    if (fee < 0 || vat < 0 || edrrf < 0) return false;

    final expectedFees = fee + vat + edrrf;
    if (transaction.totalFeesMinor != null &&
        transaction.totalFeesMinor != expectedFees) {
      return false;
    }

    final expectedDebit = transaction.amountMinor + expectedFees;
    if (transaction.totalDeductedMinor != null &&
        transaction.totalDeductedMinor != expectedDebit) {
      return false;
    }

    // Balance is an externally reported snapshot; do not treat as ledger truth,
    // but reject obviously impossible values.
    if (transaction.availableBalanceMinor != null &&
        transaction.availableBalanceMinor! < 0) {
      return false;
    }
    return true;
  }

  static String? _extractReference(String message) {
    final m = _referencePattern.firstMatch(message);
    if (m == null) return null;
    final value = m.group(1)?.trim();
    if (value == null || value.isEmpty) return null;
    // Avoid capturing common words.
    final lower = value.toLowerCase();
    if (lower == 'other' || lower == 'bank' || lower == 'etb') return null;
    return value;
  }

  static int? _parseAmount(RegExp pattern, String message) {
    final m = pattern.firstMatch(message);
    if (m == null) return null;
    return AmountParser.parseMinor(m.group(1)!);
  }

  static String? _normalizeDestinationBank(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.isEmpty) return null;
    if (normalized == 'commercial bank of ethiopia' || normalized == 'cbe') {
      return 'COMMERCIAL_BANK_OF_ETHIOPIA';
    }
    // Keep unknown banks as normalized upper snake-ish label rather than dropping.
    return normalized.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static String _buildDescription({
    String? destinationBank,
    String? maskedRecipient,
  }) {
    final parts = <String>['Awash interbank transfer'];
    if (maskedRecipient != null && maskedRecipient.isNotEmpty) {
      parts.add('to $maskedRecipient');
    }
    if (destinationBank != null && destinationBank.isNotEmpty) {
      parts.add('($destinationBank)');
    }
    parts.add('[UNCLASSIFIED_TRANSFER]');
    return parts.join(' ');
  }

  /// Mask an account number, keeping at most last 4 chars visible.
  static String? maskAccount(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length <= 4) return '****';
    final tail = trimmed.substring(trimmed.length - 4);
    return '${'*' * (trimmed.length - 4)}$tail';
  }

  /// Mask a personal name for normal UI/log display (first name + initials).
  static String? maskName(String? value) {
    if (value == null) return null;
    final trimmed = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(' ');
    if (parts.length == 1) {
      final p = parts.first;
      if (p.length <= 2) return '${p[0]}*';
      return '${p.substring(0, 2)}***';
    }
    return parts
        .asMap()
        .entries
        .map((e) => e.key == 0 ? e.value : '${e.value[0]}.')
        .join(' ');
  }
}
