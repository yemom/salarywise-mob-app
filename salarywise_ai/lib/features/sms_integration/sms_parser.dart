import 'package:equatable/equatable.dart';

/// Direction of a financial transaction as observed in an SMS.
enum SmsTransactionDirection {
  credit,   // money received into the account/wallet
  debit,    // money sent out of the account/wallet
  unknown,  // direction could not be determined
}

/// Type of financial event described by the SMS.
enum SmsTransactionType {
  moneyTransfer,     // sent/received between persons or wallets
  cashWithdrawal,    // ATM or agent withdrawal
  cashDeposit,       // deposit into account/wallet
  bankCharge,        // bank or wallet service charge
  serviceFee,        // transaction service fee
  refund,            // refund of a previous payment
  reversal,          // reversed transaction
  failedTransaction, // transaction that failed
  pendingTransaction, // transaction still pending
  income,            // salary or other income received
  other,             // could not be classified
}

/// Provenance of a transaction record (how it entered the ledger).
enum SmsProvenance { manual, smsImported, bankApi, systemGenerated }

/// Status of a parsed SMS transaction before user confirmation.
enum SmsParseStatus {
  confirmed,    // high confidence, auto-recorded per user settings
  pendingReview, // low confidence, needs user confirmation
  rejected,     // not a financial transaction or parser gave up
}

/// The result of parsing a single SMS message.
class SmsParseResult extends Equatable {
  final ParsedSmsTransaction? transaction;
  final SmsParseStatus status;
  final String? rejectionReason;
  final double confidence;

  const SmsParseResult({
    this.transaction,
    this.status = SmsParseStatus.pendingReview,
    this.rejectionReason,
    this.confidence = 0.0,
  });

  @override
  List<Object?> get props => [transaction, status, rejectionReason, confidence];
}

/// A parsed financial transaction extracted from an SMS.
///
/// Monetary amounts are stored in integer minor units (e.g. cents for ETB) to
/// keep decimal-safe accounting across Flutter and the Spring Boot backend.
class ParsedSmsTransaction extends Equatable {
  /// Provider identifier (e.g. "telebirr").
  final String provider;

  /// Notification format identifier (e.g. "CBE_INTERBANK_AWASHPAY").
  final String? notificationFormat;

  /// SMS sender identifier (short code or alphanumeric sender ID).
  final String? senderId;

  /// Transaction reference / transaction number from the SMS.
  final String? transactionReference;

  /// Amount in minor units (positive magnitude; direction is separate).
  final int amountMinor;

  /// ISO 4217 currency code (e.g. "ETB").
  final String currency;

  /// Whether the money moved into (credit) or out of (debit) the account.
  final SmsTransactionDirection direction;

  /// Type of financial event.
  final SmsTransactionType type;

  /// When the transaction occurred.
  final DateTime transactionDate;

  /// Account owner name as extracted/matched.
  final String? accountOwner;

  /// Source account (masked).
  final String? sourceAccount;

  /// Destination account (masked).
  final String? destinationAccount;

  /// Counterparty name (recipient for debit, sender for credit).
  final String? counterpartyName;

  /// Counterparty account/phone (masked).
  final String? counterpartyAccount;

  /// Merchant or recipient name, if present (legacy convenience).
  final String? merchant;

  /// Sender or payer name, if present (legacy convenience).
  final String? payer;

  /// Masked account / phone number, if present.
  final String? maskedAccount;

  /// Human-readable description.
  final String? description;

  /// Service fee / charge in minor units.
  final int? feeMinor;

  /// VAT amount in minor units.
  final int? vatAmountMinor;

  /// VAT percentage applied, if present.
  final int? vatPercent;

  /// Other fees (disaster recovery, EDRRF, etc.) in minor units.
  final int? additionalFeesMinor;

  /// Total debited including all fees (for debit transactions).
  final int? totalDeductedMinor;

  /// Total credited (for credit transactions).
  final int? totalCreditedMinor;

  /// Available balance after the transaction, in minor units.
  final int? availableBalanceMinor;

  /// Optional receipt URL extracted from the SMS.
  final String? receiptUrl;

  /// Validation status: "valid", "needs_review", "invalid".
  final String validationStatus;

  /// Original raw SMS message (kept only under retention/consent policy).
  final String? rawMessage;

  /// Parser confidence score from 0.0 to 1.0.
  final double confidence;

  const ParsedSmsTransaction({
    required this.provider,
    this.notificationFormat,
    this.senderId,
    this.transactionReference,
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.type,
    required this.transactionDate,
    this.accountOwner,
    this.sourceAccount,
    this.destinationAccount,
    this.counterpartyName,
    this.counterpartyAccount,
    this.merchant,
    this.payer,
    this.maskedAccount,
    this.description,
    this.feeMinor,
    this.vatAmountMinor,
    this.vatPercent,
    this.additionalFeesMinor,
    this.totalDeductedMinor,
    this.totalCreditedMinor,
    this.availableBalanceMinor,
    this.receiptUrl,
    this.validationStatus = 'valid',
    this.rawMessage,
    required this.confidence,
  });

  /// Whether the transaction has enough information to be saved without user
  /// review (amount and direction are known; reference may be missing for some CBE SMS).
  bool get isComplete =>
      amountMinor > 0 && direction != SmsTransactionDirection.unknown;

  @override
  List<Object?> get props => [
        provider,
        notificationFormat,
        senderId,
        transactionReference,
        amountMinor,
        currency,
        direction,
        type,
        transactionDate,
        accountOwner,
        sourceAccount,
        destinationAccount,
        counterpartyName,
        counterpartyAccount,
        merchant,
        payer,
        maskedAccount,
        description,
        feeMinor,
        vatAmountMinor,
        vatPercent,
        additionalFeesMinor,
        totalDeductedMinor,
        totalCreditedMinor,
        availableBalanceMinor,
        receiptUrl,
        validationStatus,
        confidence,
      ];
}

/// Every SMS parser must implement this interface. Providers are registered in
/// [SmsParserRegistry] and tried in order until one claims the message.
abstract class FinancialSmsParser {
  /// Stable provider identifier (e.g. "telebirr").
  String get providerId;

  /// Human-readable display name.
  String get displayName;

  /// Sender identifiers (short codes, alphanumeric sender IDs, phone numbers)
  /// that this parser handles. Matching is case-insensitive.
  List<String> get senderIdentifiers;

  /// Whether this parser can handle a message from [sender] with [message].
  bool supports(String sender, String message);

  /// Parse the message into a [ParsedSmsTransaction]. Returns null when the
  /// message cannot be parsed.
  ParsedSmsTransaction? parse(String sender, String message);

  /// Validate a parsed transaction. Returns false when required fields are
  /// missing or the numbers don't add up.
  bool validate(ParsedSmsTransaction transaction);

  /// Transaction types this parser can produce.
  Set<SmsTransactionType> get supportedTransactionTypes;

  /// Default currency for this provider (e.g. "ETB").
  String get currency;

  /// Minimum confidence (0.0-1.0) below which the transaction requires user
  /// confirmation before being recorded.
  double get minConfidence;
}

/// Confidence band used to decide auto-record vs. review.
class ConfidenceBand {
  const ConfidenceBand(this.label, this.minScore);

  final String label;
  final double minScore;

  static ConfidenceBand forScore(double score) {
    if (score >= 0.85) return const ConfidenceBand('high', 0.85);
    if (score >= 0.60) return const ConfidenceBand('medium', 0.60);
    return const ConfidenceBand('low', 0.0);
  }
}

/// Parses amounts like "ETB 435.00", "435", "43,500.00" into minor units.
class AmountParser {
  static final _pattern = RegExp(
    r'ETB\s*([\d][\d,]*\.?\d*)',
    caseSensitive: false,
  );

  /// Extract the first ETB amount from [text] and return minor units, or null.
  static int? parseFirst(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    return parseMinor(match.group(1)!);
  }

  /// Parse an amount string like "435.00" or "43,500.00" into minor units.
  static int? parseMinor(String amount) {
    final cleaned = amount.replaceAll(RegExp(r'[,\s]'), '');
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite || value < 0) return null;
    return (value * 100).round();
  }
}

/// Parses dates in common Ethiopian SMS formats.
class DateParser {
  static const _formats = [
    r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})',   // DD/MM/YYYY or MM/DD/YYYY
    r'(\d{1,2})[/-](\d{1,2})[/-](\d{2})',    // DD/MM/YY
  ];

  /// Best-effort date extraction. Assumes day-first (DD/MM/YYYY) which is the
  /// common Ethiopian convention. Returns null when no date is found.
  static DateTime? parse(String text) {
    for (final fmt in _formats) {
      final regExp = RegExp(fmt);
      final match = regExp.firstMatch(text);
      if (match == null) continue;
      final d1 = int.tryParse(match.group(1)!);
      final d2 = int.tryParse(match.group(2)!);
      var d3 = int.tryParse(match.group(3)!);
      if (d1 == null || d2 == null || d3 == null) continue;
      if (d3 < 100) d3 += 2000;
      // Try DD/MM/YYYY first (Ethiopian convention), fall back to MM/DD/YYYY.
      final candidates = <DateTime?>[
        _tryDate(d3, d2, d1),
        _tryDate(d3, d1, d2),
      ];
      for (final c in candidates) {
        if (c != null) return c;
      }
    }
    return null;
  }

  static DateTime? _tryDate(int year, int month, int day) {
    try {
      return DateTime(year, month, day);
    } on RangeError {
      return null;
    }
  }
}

/// Parses times like "14:30", "2:30 PM", "14:30:00".
class TimeParser {
  static final _pattern = RegExp(
    r'(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM|am|pm)?',
  );

  static DateTime? parseTimeOnly(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    var h = hour;
    final amPm = match.group(4);
    if (amPm != null) {
      final upper = amPm.toUpperCase();
      if (upper == 'PM' && h < 12) h += 12;
      if (upper == 'AM' && h == 12) h = 0;
    }
    return DateTime(2000, 1, 1, h, minute);
  }
}

/// Combines a date and optional time into a single DateTime.
DateTime? combineDateTime(DateTime? date, DateTime? time) {
  if (date == null) return null;
  if (time == null) return date;
  return DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
}

/// Extracts the first text between opening and closing delimiters.
String? _between(String text, String open, String close) {
  final oi = text.indexOf(open);
  if (oi < 0) return null;
  final start = oi + open.length;
  final ci = text.indexOf(close, start);
  if (ci < 0) return null;
  return text.substring(start, ci).trim();
}
