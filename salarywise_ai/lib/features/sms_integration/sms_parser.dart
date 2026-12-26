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

  /// When the transaction occurred (from message if present, else receivedAt).
  final DateTime transactionDate;

  /// When the SMS was received on device (metadata). Kept separate from
  /// transaction timestamp when the message does not include an explicit time.
  final DateTime? receivedAt;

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

  /// Destination bank name for interbank transfers.
  final String? destinationBank;

  /// Channel label (e.g. AWASHPAY).
  final String? channel;

  /// Total fees (service charge + VAT + other levies) in minor units.
  final int? totalFeesMinor;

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
    this.receivedAt,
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
    this.destinationBank,
    this.channel,
    this.totalFeesMinor,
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
        receivedAt,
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
        destinationBank,
        channel,
        totalFeesMinor,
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
  ParsedSmsTransaction? parse(String sender, String message, {DateTime? receivedAt});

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
/// Uses integer decimal parsing (no double) for financial safety.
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
  /// Rejects malformed, negative, or >2-decimal values.
  static int? parseMinor(String amount) {
    final cleaned = amount.replaceAll(RegExp(r'[,\s]'), '').trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('-')) return null;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(cleaned)) return null;

    final parts = cleaned.split('.');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]);
    if (whole == null || whole < 0) return null;

    var fraction = 0;
    if (parts.length == 2) {
      final fracStr = parts[1];
      if (fracStr.length > 2) return null; // reject unsupported precision
      final padded = fracStr.padRight(2, '0');
      fraction = int.tryParse(padded) ?? -1;
      if (fraction < 0) return null;
    } else if (parts.length > 2) {
      return null;
    }

    // minor units = whole*100 + fraction
    return whole * 100 + fraction;
  }
}

/// Parses dates in common Ethiopian SMS formats.
class DateParser {
  /// Supports DD/MM/YYYY, DD-MM-YYYY, YYYY-MM-DD. Validates real calendar dates.
  static DateTime? parse(String text) {
    final iso = RegExp(r'\b(\d{4})-(\d{2})-(\d{2})\b').firstMatch(text);
    if (iso != null) {
      final y = int.tryParse(iso.group(1)!);
      final m = int.tryParse(iso.group(2)!);
      final d = int.tryParse(iso.group(3)!);
      final dt = (y != null && m != null && d != null) ? _validatedDate(y, m, d) : null;
      if (dt != null) return dt;
    }

    final dmy = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{4})\b').firstMatch(text);
    if (dmy != null) {
      final a = int.tryParse(dmy.group(1)!);
      final b = int.tryParse(dmy.group(2)!);
      final y = int.tryParse(dmy.group(3)!);
      if (a != null && b != null && y != null) {
        final ddmmyyyy = _validatedDate(y, b, a); // DD/MM/YYYY preferred
        final mmddyyyy = _validatedDate(y, a, b);
        if (a > 12 && ddmmyyyy != null) return ddmmyyyy;
        if (b > 12 && mmddyyyy != null) return mmddyyyy;
        if (ddmmyyyy != null) return ddmmyyyy;
        if (mmddyyyy != null) return mmddyyyy;
      }
    }

    final dmy2 = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{2})\b').firstMatch(text);
    if (dmy2 != null) {
      final a = int.tryParse(dmy2.group(1)!);
      final b = int.tryParse(dmy2.group(2)!);
      var y = int.tryParse(dmy2.group(3)!);
      if (a != null && b != null && y != null) {
        y += 2000;
        final dt = _validatedDate(y, b, a);
        if (dt != null) return dt;
      }
    }
    return null;
  }

  static DateTime? _validatedDate(int year, int month, int day) {
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    final dt = DateTime(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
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
