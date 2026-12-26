import 'identity_resolver.dart';
import 'sms_parser.dart';

/// Parser for Telebirr (Ethio telecom E-Money) SMS notifications.
///
/// Supported formats:
/// - Outgoing transfer: "You have transferred ETB ... to ... on ... Your transaction number is ..."
/// - Incoming transfer: "You have received ETB ... by transaction number ... from ... to your telebirr Account ..."
class TelebirrSmsParser implements FinancialSmsParser {
  TelebirrSmsParser({IdentityResolver? identityResolver})
      : _identity = identityResolver ?? const IdentityResolver();

  final IdentityResolver _identity;
  @override
  final String providerId = 'telebirr';

  @override
  final String displayName = 'Telebirr';

  /// Verified Telebirr sender identifiers (alphanumeric sender IDs / short codes).
  @override
  final List<String> senderIdentifiers = const [
    'TELEBIRR',
    'Telebirr',
    'telebirr',
    'ETHIO TELECOM',
    'Ethio Telecom',
  ];

  @override
  final Set<SmsTransactionType> supportedTransactionTypes = const {
    SmsTransactionType.moneyTransfer,
    SmsTransactionType.serviceFee,
  };

  @override
  final String currency = 'ETB';

  /// Transactions below this confidence require user confirmation.
  @override
  final double minConfidence = 0.80;

  // ------------------------------------------------------------------
  // Regex patterns (one pattern per field - no monolithic regex)
  // ------------------------------------------------------------------

  /// Matches "You have transferred ETB 435.00 to ..." (debit/outgoing)
  static final RegExp _transferDebitPattern = RegExp(
    r'you\s+have\s+transferred\s+ETB\s*([\d][\d,]*\.?\d*)\s+to\s+',
    caseSensitive: false,
    multiLine: true,
    dotAll: true,
  );

  /// Incoming transfer (Format D): "You have received ETB 1,000.00 by transaction number DLP14QG9RJ on 2026-12-25 11:22:14 from Commercial Bank of Ethiopia to your telebirr Account 251934046279 - Esrom Basazinaw Geda. Your current balance is ETB 1,015.31."
  static final RegExp _incomingPattern = RegExp(
    r'you\s+have\s+received\s+ETB\s*([\d][\d,]*\.?\d*)\s+by\s+transaction\s+number\s+([A-Za-z0-9]+)\s+on\s+(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})\s+from\s+(.+?)\s+to\s+your\s+telebirr\s+Account\s+([0-9*]+)\s*-\s*(.+?)\.\s*Your\s+current\s+balance\s+is\s+ETB\s*([\d][\d,]*\.?\d*)',
    caseSensitive: false,
    multiLine: true,
    dotAll: true,
  );

  /// Generic credit fallback.
  static final RegExp _transferCreditPattern = RegExp(
    r'you\s+have\s+received\s+ETB\s*([\d][\d,]*\.?\d*)\s+from\s+',
    caseSensitive: false,
    multiLine: true,
    dotAll: true,
  );

  /// Matches "to [RECIPIENT] ([MASKED_PHONE])"
  static final RegExp _recipientPattern = RegExp(
    r'to\s+(.+?)\s*\(([^)]*)\)',
    caseSensitive: false,
    multiLine: true,
    dotAll: true,
  );

  /// Matches "on [DATE] [TIME]"
  static final RegExp _dateTimePattern = RegExp(
    r'on\s+(.+?)\.',
    caseSensitive: false,
    multiLine: true,
    dotAll: true,
  );

  /// Matches "Your transaction number is [REFERENCE]"
  static final RegExp _referencePattern = RegExp(
    r'transaction\s+number\s+is\s+([\w\d\-]+)',
    caseSensitive: false,
  );

  /// Matches "The service fee is ETB [FEE]"
  static final RegExp _feePattern = RegExp(
    r'service\s+fee\s+is\s+ETB\s*([\d][\d,]*\.?\d*)',
    caseSensitive: false,
  );

  /// Matches "[VAT_PERCENT]% VAT on the service fee is ETB [VAT_AMOUNT]"
  static final RegExp _vatPattern = RegExp(
    r'(\d{1,3})\s*%\s*VAT\s+on\s+the\s+service\s+fee\s+is\s+ETB\s*([\d][\d,]*\.?\d*)',
    caseSensitive: false,
  );

  /// Matches "Your current E-Money Account balance is ETB [BALANCE]"
  static final RegExp _balancePattern = RegExp(
    r'current\s+E-?Money\s+Account\s+balance\s+is\s+ETB\s*([\d][\d,]*\.?\d*)',
    caseSensitive: false,
  );

  @override
  bool supports(String sender, String message) {
    final lower = message.toLowerCase();
    final hasTelebirrMarker = lower.contains('telebirr') || lower.contains('e-money');
    final hasTransferMarker =
        lower.contains('you have transferred etb') ||
        lower.contains('you have received etb');
    final hasEtb = lower.contains('etb');

    if (_isKnownSender(sender) && hasTransferMarker && hasEtb) return true;
    if (hasTelebirrMarker && hasTransferMarker && hasEtb) return true;
    // Also accept strong Telebirr-pattern messages (e.g. short code 127) that include
    // transaction number + e-money balance markers.
    if (hasTransferMarker && hasEtb && lower.contains('transaction number is') && lower.contains('current')) {
      return true;
    }
    return false;
  }

  @override
  ParsedSmsTransaction? parse(String sender, String message, {DateTime? receivedAt}) {
    // Incoming transfer (Format D) - most specific first.
    final incoming = _incomingPattern.firstMatch(message);
    if (incoming != null) {
      return _parseIncoming(sender, message, incoming);
    }

    // Debit (money transferred out)
    final debitMatch = _transferDebitPattern.firstMatch(message);
    if (debitMatch != null) {
      return _buildTransaction(
        sender: sender,
        message: message,
        direction: SmsTransactionDirection.debit,
        type: SmsTransactionType.moneyTransfer,
        amountMatch: debitMatch,
        receivedAt: receivedAt,
      );
    }

    // Credit (money received) generic
    final creditMatch = _transferCreditPattern.firstMatch(message);
    if (creditMatch != null) {
      return _buildTransaction(
        sender: sender,
        message: message,
        direction: SmsTransactionDirection.credit,
        type: SmsTransactionType.moneyTransfer,
        amountMatch: creditMatch,
        receivedAt: receivedAt,
      );
    }

    return null;
  }

  ParsedSmsTransaction? _parseIncoming(String sender, String message, RegExpMatch m) {
    final amountMinor = AmountParser.parseMinor(m.group(1)!);
    if (amountMinor == null) return null;
    final reference = m.group(2)!.trim();
    final dateTimeRaw = m.group(3)!.trim();
    final sourceInstitution = m.group(4)!.trim();
    final destinationWallet = m.group(5)!.trim();
    final ownerName = m.group(6)!.trim();
    final balanceMinor = AmountParser.parseMinor(m.group(7)!);

    final dtParts = dateTimeRaw.split(' ');
    final dateParts = dtParts[0].split('-');
    final timeParts = dtParts.length > 1 ? dtParts[1].split(':') : ['0', '0', '0'];
    final txDate = DateTime(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
      timeParts.length > 2 ? int.parse(timeParts[2]) : 0,
    );

    final greetingName = _identity.extractGreetingName(message);
    final owner = _identity.resolveAccountOwner(
      message: message,
      explicitOwnerFromMessage: ownerName,
    );

    return ParsedSmsTransaction(
      provider: providerId,
      notificationFormat: 'TELEBIRR_INCOMING_INTERBANK',
      senderId: sender,
      transactionReference: reference,
      amountMinor: amountMinor,
      currency: currency,
      direction: SmsTransactionDirection.credit,
      type: SmsTransactionType.moneyTransfer,
      transactionDate: txDate,
      accountOwner: owner ?? (ownerName.isNotEmpty ? ownerName : greetingName),
      destinationAccount: destinationWallet,
      counterpartyName: sourceInstitution,
      counterpartyAccount: null,
      payer: sourceInstitution,
      maskedAccount: destinationWallet,
      description: 'Received from $sourceInstitution via Telebirr',
      totalCreditedMinor: amountMinor,
      availableBalanceMinor: balanceMinor,
      validationStatus: 'valid',
      rawMessage: message,
      confidence: 0.95,
    );
  }

  @override
  bool validate(ParsedSmsTransaction transaction) {
    if (transaction.amountMinor <= 0) return false;
    if (transaction.transactionReference == null ||
        transaction.transactionReference!.isEmpty) {
      return false;
    }
    if (transaction.direction == SmsTransactionDirection.unknown) return false;
    // Total deducted must be consistent when all components are present.
    if (transaction.totalDeductedMinor != null &&
        transaction.feeMinor != null &&
        transaction.vatAmountMinor != null) {
      final expected =
          transaction.amountMinor + transaction.feeMinor! + transaction.vatAmountMinor!;
      if ((transaction.totalDeductedMinor! - expected).abs() > 2) return false;
    }
    return true;
  }

  // ------------------------------------------------------------------
  // Internal builders
  // ------------------------------------------------------------------

  ParsedSmsTransaction? _buildTransaction({
    required String sender,
    required String message,
    required SmsTransactionDirection direction,
    required SmsTransactionType type,
    required RegExpMatch amountMatch,
    DateTime? receivedAt,
  }) {
    final amountMinor = AmountParser.parseMinor(amountMatch.group(1)!);
    if (amountMinor == null || amountMinor <= 0) return null;

    // Recipient / masked phone
    String? recipient;
    String? maskedPhone;
    final recipientMatch = _recipientPattern.firstMatch(message);
    if (recipientMatch != null) {
      recipient = recipientMatch.group(1)?.trim();
      maskedPhone = recipientMatch.group(2)?.trim();
    }

    // Date and time
    final dateTimeText = _dateTimePattern.firstMatch(message)?.group(1)?.trim();
    DateTime? transactionDate;
    if (dateTimeText != null) {
      final date = DateParser.parse(dateTimeText);
      final time = TimeParser.parseTimeOnly(dateTimeText);
      transactionDate = combineDateTime(date, time);
    }

    // Reference
    final reference =
        _referencePattern.firstMatch(message)?.group(1)?.trim();

    // Fee
    final feeMinor =
        _feePattern.firstMatch(message) != null
            ? AmountParser.parseMinor(
                _feePattern.firstMatch(message)!.group(1)!)
            : null;

    // VAT
    int? vatPercent;
    int? vatAmountMinor;
    final vatMatch = _vatPattern.firstMatch(message);
    if (vatMatch != null) {
      vatPercent = int.tryParse(vatMatch.group(1)!);
      vatAmountMinor = AmountParser.parseMinor(vatMatch.group(2)!);
    }

    // Balance
    final availableBalanceMinor =
        _balancePattern.firstMatch(message) != null
            ? AmountParser.parseMinor(
                _balancePattern.firstMatch(message)!.group(1)!)
            : null;

    // Total deducted = amount + fee + VAT
    int? totalDeductedMinor;
    if (feeMinor != null && vatAmountMinor != null) {
      totalDeductedMinor = amountMinor + feeMinor + vatAmountMinor;
    } else if (feeMinor != null) {
      totalDeductedMinor = amountMinor + feeMinor;
    }

    final greetingName = _identity.extractGreetingName(message);
    final owner = _identity.resolveAccountOwner(message: message);

    final merchant = recipient;
    final description = direction == SmsTransactionDirection.debit
        ? 'Transferred to ${recipient ?? 'unknown'} via Telebirr'
        : 'Received from ${recipient ?? 'unknown'} via Telebirr';

    var confidence = 0.70;
    if (reference != null && reference.isNotEmpty) confidence += 0.15;
    if (transactionDate != null) confidence += 0.10;
    if (feeMinor != null) confidence += 0.05;
    confidence = confidence.clamp(0.0, 1.0);

    return ParsedSmsTransaction(
      provider: providerId,
      notificationFormat: direction == SmsTransactionDirection.debit
          ? 'TELEBIRR_P2P_TRANSFER'
          : 'TELEBIRR_P2P_RECEIVED',
      senderId: sender,
      transactionReference: reference,
      amountMinor: amountMinor,
      currency: currency,
      direction: direction,
      type: type,
      transactionDate: transactionDate ?? receivedAt ?? DateTime.now(),
      accountOwner: owner ?? greetingName,
      counterpartyName: merchant,
      counterpartyAccount: maskedPhone,
      destinationAccount: direction == SmsTransactionDirection.debit ? maskedPhone : null,
      merchant: merchant,
      maskedAccount: maskedPhone,
      description: description,
      feeMinor: feeMinor,
      availableBalanceMinor: availableBalanceMinor,
      totalDeductedMinor: direction == SmsTransactionDirection.debit ? totalDeductedMinor : null,
      totalCreditedMinor: direction == SmsTransactionDirection.credit ? amountMinor : null,
      vatPercent: vatPercent,
      vatAmountMinor: vatAmountMinor,
      validationStatus: 'valid',
      rawMessage: message,
      confidence: confidence,
    );
  }

  bool _isKnownSender(String? sender) {
    if (sender == null || sender.isEmpty) return false;
    final lower = sender.toLowerCase();
    return senderIdentifiers.any((id) => id.toLowerCase() == lower) ||
        lower.contains('telebirr') ||
        lower.contains('ethio');
  }
}
