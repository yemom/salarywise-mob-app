import 'identity_resolver.dart';
import 'sms_parser.dart';

/// Parser for Commercial Bank of Ethiopia (CBE) SMS notifications.
///
/// Handles:
/// - Outgoing account transfer (debit): "You have successfully transferred ETB ..."
/// - Incoming account transfer (credit): "You have received ETB ..."
class CbeSmsParser implements FinancialSmsParser {
  CbeSmsParser({IdentityResolver? identityResolver})
      : _identity = identityResolver ?? const IdentityResolver();

  final IdentityResolver _identity;

  @override
  String get providerId => 'cbe';

  @override
  String get displayName => 'Commercial Bank of Ethiopia';

  @override
  List<String> get senderIdentifiers => const ['CBE', 'CBE-BANK', 'CBEBANK', 'Commercial Bank of Ethiopia'];

  @override
  Set<SmsTransactionType> get supportedTransactionTypes =>
      const {SmsTransactionType.moneyTransfer};

  @override
  String get currency => 'ETB';

  @override
  double get minConfidence => 0.80;

  static final _debitPattern = RegExp(
    r'You have successfully transferred\s+ETB\s*([\d,]+(?:\.\d{1,2})?)\s+from\s+account\s+([A-Za-z0-9*]+)\s+to\s+account\s+([A-Za-z0-9*]+)\s*\(([^)]+)\)',
    caseSensitive: false,
  );

  static final _creditPattern = RegExp(
    r'You have received\s+ETB\s*([\d,]+(?:\.\d{1,2})?)\s+from\s+account\s+([A-Za-z0-9*]+)\s*\(([^)]+)\)\s+to\s+your\s+account\s+([A-Za-z0-9*]+)',
    caseSensitive: false,
  );

  static final _serviceChargePattern = RegExp(r'Service charge of\s+ETB\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _vatPattern = RegExp(r'VAT\s*\((\d{1,3})%\)\s*of\s+ETB\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  // Disaster Recovery(5%) of 0.03
  static final _disasterRecoveryPattern = RegExp(r'Disaster Recovery\s*\(\d+%\)\s*of\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _totalPattern = RegExp(r'with total of\s+ETB\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _balancePattern = RegExp(r'(?:Your current balance is|current balance is)\s+ETB\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);

  @override
  bool supports(String sender, String message) {
    final lower = message.toLowerCase();
    final hasCbeMarker = lower.contains('commercial bank of ethiopia') ||
        _isKnownSender(sender) ||
        lower.contains('cbe');
    final hasTransfer = lower.contains('transferred etb') || lower.contains('received etb');
    // Exclude the interbank/AwashPay-format "transferred to other bank" which is handled by CbeInterbankParser.
    if (lower.contains('transferred to other bank')) return false;
    return hasCbeMarker && hasTransfer && lower.contains('etb');
  }

  @override
  ParsedSmsTransaction? parse(String sender, String message, {DateTime? receivedAt}) {
    final debit = _debitPattern.firstMatch(message);
    if (debit != null) return _parseDebit(sender, message, debit, receivedAt: receivedAt);
    final credit = _creditPattern.firstMatch(message);
    if (credit != null) return _parseCredit(sender, message, credit, receivedAt: receivedAt);
    return null;
  }

  ParsedSmsTransaction? _parseDebit(String sender, String message, RegExpMatch m, {DateTime? receivedAt}) {
    final amountMinor = AmountParser.parseMinor(m.group(1)!);
    if (amountMinor == null) return null;
    final sourceAccount = m.group(2)!.trim();
    final destinationAccount = m.group(3)!.trim();
    final counterparty = m.group(4)!.trim();

    final feeMinor = _parseAmount(_serviceChargePattern, message);
    final vatMatch = _vatPattern.firstMatch(message);
    final vatPercent = vatMatch != null ? int.tryParse(vatMatch.group(1)!) : null;
    final vatMinor = vatMatch != null ? AmountParser.parseMinor(vatMatch.group(2)!) : null;
    final drMinor = _parseAmount(_disasterRecoveryPattern, message);
    final totalMinor = _parseAmount(_totalPattern, message);
    final balanceMinor = _parseAmount(_balancePattern, message);

    final calcTotal = amountMinor + (feeMinor ?? 0) + (vatMinor ?? 0) + (drMinor ?? 0);
    final resolvedTotal = totalMinor ?? calcTotal;
    final totalsMatch = totalMinor == null || (totalMinor - calcTotal).abs() <= 2;

    final greetingName = _identity.extractGreetingName(message);
    final owner = _identity.resolveAccountOwner(message: message);

    var confidence = 0.75;
    if (greetingName != null) confidence += 0.05;
    if (balanceMinor != null) confidence += 0.05;
    if (totalsMatch) confidence += 0.10;
    if (totalMinor != null) confidence += 0.05;
    confidence = confidence.clamp(0.0, 1.0);

    return ParsedSmsTransaction(
      provider: providerId,
      notificationFormat: 'CBE_ACCOUNT_TRANSFER',
      senderId: sender,
      transactionReference: null, // CBE SMS may not include reference
      amountMinor: amountMinor,
      currency: currency,
      direction: SmsTransactionDirection.debit,
      type: SmsTransactionType.moneyTransfer,
      transactionDate: receivedAt ?? DateTime.now(), // no explicit date in this format; use SMS received timestamp
      accountOwner: owner ?? greetingName,
      sourceAccount: sourceAccount,
      destinationAccount: destinationAccount,
      counterpartyName: counterparty,
      counterpartyAccount: destinationAccount,
      merchant: counterparty,
      maskedAccount: sourceAccount,
      description: 'Transferred to $counterparty via CBE',
      feeMinor: feeMinor,
      vatAmountMinor: vatMinor,
      vatPercent: vatPercent,
      additionalFeesMinor: drMinor,
      totalDeductedMinor: resolvedTotal,
      availableBalanceMinor: balanceMinor,
      validationStatus: totalsMatch ? 'valid' : 'needs_review',
      rawMessage: message,
      confidence: confidence,
    );
  }

  ParsedSmsTransaction? _parseCredit(String sender, String message, RegExpMatch m, {DateTime? receivedAt}) {
    final amountMinor = AmountParser.parseMinor(m.group(1)!);
    if (amountMinor == null) return null;
    final sourceAccount = m.group(2)!.trim();
    final counterparty = m.group(3)!.trim();
    final destinationAccount = m.group(4)!.trim();
    final balanceMinor = _parseAmount(_balancePattern, message);

    final greetingName = _identity.extractGreetingName(message);
    final owner = _identity.resolveAccountOwner(message: message);

    var confidence = 0.75;
    if (greetingName != null) confidence += 0.10;
    if (balanceMinor != null) confidence += 0.10;
    confidence = confidence.clamp(0.0, 1.0);

    return ParsedSmsTransaction(
      provider: providerId,
      notificationFormat: 'CBE_ACCOUNT_TRANSFER_RECEIVED',
      senderId: sender,
      transactionReference: null,
      amountMinor: amountMinor,
      currency: currency,
      direction: SmsTransactionDirection.credit,
      type: SmsTransactionType.moneyTransfer,
      transactionDate: receivedAt ?? DateTime.now(),
      accountOwner: owner ?? greetingName,
      sourceAccount: sourceAccount,
      destinationAccount: destinationAccount,
      counterpartyName: counterparty,
      counterpartyAccount: sourceAccount,
      payer: counterparty,
      maskedAccount: destinationAccount,
      description: 'Received from $counterparty via CBE',
      totalCreditedMinor: amountMinor,
      availableBalanceMinor: balanceMinor,
      validationStatus: 'valid',
      rawMessage: message,
      confidence: confidence,
    );
  }

  @override
  bool validate(ParsedSmsTransaction transaction) {
    if (transaction.amountMinor <= 0) return false;
    if (transaction.direction == SmsTransactionDirection.unknown) return false;
    if (transaction.direction == SmsTransactionDirection.debit) {
      final calc = transaction.amountMinor +
          (transaction.feeMinor ?? 0) +
          (transaction.vatAmountMinor ?? 0) +
          (transaction.additionalFeesMinor ?? 0);
      if (transaction.totalDeductedMinor != null &&
          (transaction.totalDeductedMinor! - calc).abs() > 2) {
        return false;
      }
    }
    return true;
  }

  int? _parseAmount(RegExp pattern, String message) {
    final m = pattern.firstMatch(message);
    if (m == null) return null;
    // For patterns where amount is group 1 or 2, pick the last numeric group.
    for (var i = m.groupCount; i >= 1; i--) {
      final g = m.group(i);
      if (g == null) continue;
      final parsed = AmountParser.parseMinor(g);
      if (parsed != null) return parsed;
    }
    return null;
  }

  bool _isKnownSender(String? sender) {
    if (sender == null) return false;
    final lower = sender.toLowerCase();
    return senderIdentifiers.any((s) => s.toLowerCase() == lower) || lower.contains('cbe');
  }
}
