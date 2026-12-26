import 'identity_resolver.dart';
import 'sms_parser.dart';

/// Parser for CBE interbank transfer notifications delivered through the
/// AwashPay-style notification format (as provided in fixtures).
///
/// Important: notification format != originating bank proof. The receipt host
/// awashpay.awashbank.com (if present) is metadata only.
class CbeInterbankParser implements FinancialSmsParser {
  static const Set<String> _knownAwashSenderIds = {
    'awashbank',
    'awash bank',
    'awash',
    'awashpay',
  };

  static bool _isKnownAwashSender(String sender) {
    final normalized = sender.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return _knownAwashSenderIds.contains(normalized);
  }
  CbeInterbankParser({IdentityResolver? identityResolver})
      : _identity = identityResolver ?? const IdentityResolver();

  final IdentityResolver _identity;

  @override
  String get providerId => 'cbe';

  @override
  String get displayName => 'CBE (Interbank Notification)';

  @override
  List<String> get senderIdentifiers => const ['CBE', 'AWASHPAY', 'AwashPay', 'CBE-BANK'];

  @override
  Set<SmsTransactionType> get supportedTransactionTypes =>
      const {SmsTransactionType.moneyTransfer};

  @override
  String get currency => 'ETB';

  @override
  double get minConfidence => 0.75;

  static final _pattern = RegExp(
    r'transferred to other bank\s+ETB\s*([\d,]+(?:\.\d{1,2})?)\s+To\s+([A-Za-z0-9*]+)\s*\(([^)]+)\)(?:\s+In\s+([A-Za-z][A-Za-z\s]+?))?(?:\s+with\s+charge\b|\.)',
    caseSensitive: false,
  );

  static final _chargePattern = RegExp(r'charge\s+of\s+([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _vatPattern = RegExp(r'VAT\s*:\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _edrrfPattern = RegExp(r'EDRRF\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _balancePattern = RegExp(r'available Balance is\s+ETB\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
  static final _urlPattern = RegExp(r'(https://[A-Za-z0-9./_-]+)', caseSensitive: false);

  @override
  bool supports(String sender, String message) {
    // Verified Awash senders are handled by the dedicated AwashBankParser.
    if (_isKnownAwashSender(sender)) return false;
    final lower = message.toLowerCase();
    return lower.contains('transferred to other bank') && lower.contains('etb');
  }

  @override
  ParsedSmsTransaction? parse(String sender, String message, {DateTime? receivedAt}) {
    final m = _pattern.firstMatch(message);
    if (m == null) return null;

    final amountMinor = AmountParser.parseMinor(m.group(1)!);
    if (amountMinor == null) return null;
    final destinationAccount = m.group(2)!.trim();
    final counterparty = m.group(3)!.trim();
    final destinationBank = m.group(4)?.trim();

    final chargeMinor = _parseAmount(_chargePattern, message);
    final vatMinor = _parseAmount(_vatPattern, message);
    final edrrfMinor = _parseAmount(_edrrfPattern, message);
    final balanceMinor = _parseAmount(_balancePattern, message);
    final urlMatch = _urlPattern.firstMatch(message);
    final receiptUrl = urlMatch?.group(1);

    final totalDebit = amountMinor + (chargeMinor ?? 0) + (vatMinor ?? 0) + (edrrfMinor ?? 0);

    final greetingName = _identity.extractGreetingName(message); // will be null for "Customer"
    final owner = _identity.resolveAccountOwner(message: message);

    // Confidence: generic greeting + no reference => needs review/medium.
    var confidence = 0.70;
    if (greetingName != null) confidence += 0.05;
    if (balanceMinor != null) confidence += 0.10;
    if (destinationBank != null && destinationBank.isNotEmpty) confidence += 0.05;
    confidence = confidence.clamp(0.0, 1.0);

    final descParts = <String>[
      'Interbank transfer to $counterparty',
      if (destinationBank != null && destinationBank.isNotEmpty) '($destinationBank)',
    ];

    return ParsedSmsTransaction(
      provider: providerId,
      notificationFormat: 'CBE_INTERBANK_AWASHPAY',
      senderId: sender,
      transactionReference: null,
      amountMinor: amountMinor,
      currency: currency,
      direction: SmsTransactionDirection.debit,
      type: SmsTransactionType.moneyTransfer,
      transactionDate: receivedAt ?? DateTime.now(),
      accountOwner: owner ?? greetingName,
      destinationAccount: destinationAccount,
      counterpartyName: counterparty,
      counterpartyAccount: destinationAccount,
      merchant: counterparty,
      description: descParts.join(' '),
      feeMinor: chargeMinor,
      vatAmountMinor: vatMinor,
      additionalFeesMinor: edrrfMinor,
      totalDeductedMinor: totalDebit,
      availableBalanceMinor: balanceMinor,
      receiptUrl: receiptUrl,
      validationStatus: 'valid',
      rawMessage: message,
      confidence: confidence,
    );
  }

  @override
  bool validate(ParsedSmsTransaction transaction) {
    if (transaction.amountMinor <= 0) return false;
    if (transaction.direction != SmsTransactionDirection.debit) return false;
    final calc = transaction.amountMinor +
        (transaction.feeMinor ?? 0) +
        (transaction.vatAmountMinor ?? 0) +
        (transaction.additionalFeesMinor ?? 0);
    if (transaction.totalDeductedMinor != null &&
        (transaction.totalDeductedMinor! - calc).abs() > 2) {
      return false;
    }
    return true;
  }

  int? _parseAmount(RegExp pattern, String message) {
    final m = pattern.firstMatch(message);
    if (m == null) return null;
    return AmountParser.parseMinor(m.group(1)!);
  }
}
