import 'package:salarywise_ai/core/utils/money.dart';
import 'sms_parser.dart';

/// User-facing or suggested classification for an SMS transaction.
enum SmsClassification {
  salary('salary', 'Salary income'),
  otherIncome('other_income', 'Other income'),
  expense('expense', 'Expense'),
  ownTransfer('own_transfer', 'Own-account transfer'),
  refund('refund', 'Refund'),
  reversal('reversal', 'Reversal'),
  unknown('unknown', 'Unknown / needs review');

  const SmsClassification(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static SmsClassification fromDb(String? value) {
    for (final c in values) {
      if (c.dbValue == value) return c;
    }
    return SmsClassification.unknown;
  }
}

/// A financial transaction parsed from an SMS, awaiting user confirmation.
class SmsTransaction {
  final String id;
  final String provider;
  final String? notificationFormat;
  final String? senderId;
  final String? transactionReference;
  final int amountMinor;
  final String currency;
  final String direction; // 'credit', 'debit', 'unknown'
  final String type;
  final DateTime transactionDate;
  final String? accountOwner;
  final String? sourceAccount;
  final String? destinationAccount;
  final String? counterpartyName;
  final String? counterpartyAccount;
  final String? merchant;
  final String? payer;
  final String? maskedAccount;
  final String? description;
  final int? feeMinor;
  final int? vatAmountMinor;
  final int? vatPercent;
  final int? additionalFeesMinor;
  final int? totalDeductedMinor;
  final int? totalCreditedMinor;
  final int? availableBalanceMinor;
  final String? receiptUrl;
  final String? destinationBank;
  final String? channel;
  final int? totalFeesMinor;
  final String validationStatus;
  final String? rawMessage;
  final double confidence;
  final String? suggestedCategory;
  final String classification;
  final String processingStatus;
  final String? reviewReason;
  final bool needsManualReview;
  final String? nativeQueueKey;
  final int? linkedTransactionId;
  final DateTime? receivedAt;
  final DateTime createdAt;

  const SmsTransaction({
    required this.id,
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
    this.destinationBank,
    this.channel,
    this.totalFeesMinor,
    this.validationStatus = 'valid',
    this.rawMessage,
    required this.confidence,
    this.suggestedCategory,
    this.classification = 'unknown',
    this.processingStatus = 'pending_review',
    this.reviewReason,
    this.needsManualReview = false,
    this.nativeQueueKey,
    this.linkedTransactionId,
    this.receivedAt,
    required this.createdAt,
  });

  /// Deterministic deduplication key based on stable fields.
  String get dedupKey {
    if (transactionReference != null && transactionReference!.isNotEmpty) {
      return [provider, transactionReference!, amountMinor.toString(), direction].join('|');
    }
    // Fallback fingerprint when reference is missing.
    return [
      provider,
      amountMinor.toString(),
      direction,
      transactionDate.toIso8601String(),
      sourceAccount ?? '',
      destinationAccount ?? '',
      counterpartyName ?? '',
      availableBalanceMinor?.toString() ?? '',
    ].join('|');
  }

  bool get isComplete =>
      amountMinor > 0 && direction != 'unknown';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider': provider,
      'notificationFormat': notificationFormat,
      'senderId': senderId,
      'transactionReference': transactionReference,
      'amountMinor': amountMinor,
      'currency': currency,
      'direction': direction,
      'type': type,
      'transactionDate': transactionDate.toIso8601String(),
      'accountOwner': accountOwner,
      'sourceAccount': sourceAccount,
      'destinationAccount': destinationAccount,
      'counterpartyName': counterpartyName,
      'counterpartyAccount': counterpartyAccount,
      'merchant': merchant,
      'payer': payer,
      'maskedAccount': maskedAccount,
      'description': description,
      'feeMinor': feeMinor,
      'vatAmountMinor': vatAmountMinor,
      'vatPercent': vatPercent,
      'additionalFeesMinor': additionalFeesMinor,
      'totalDeductedMinor': totalDeductedMinor,
      'totalCreditedMinor': totalCreditedMinor,
      'availableBalanceMinor': availableBalanceMinor,
      'receiptUrl': receiptUrl,
      'destinationBank': destinationBank,
      'channel': channel,
      'totalFeesMinor': totalFeesMinor,
      'validationStatus': validationStatus,
      'rawMessage': rawMessage,
      'confidence': confidence,
      'suggestedCategory': suggestedCategory,
      'receivedAt': receivedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SmsTransaction.fromJson(Map<String, dynamic> json) {
    return SmsTransaction(
      id: json['id'] as String,
      provider: json['provider'] as String,
      notificationFormat: json['notificationFormat'] as String?,
      senderId: json['senderId'] as String?,
      transactionReference: json['transactionReference'] as String?,
      amountMinor: (json['amountMinor'] as num).toInt(),
      currency: json['currency'] as String? ?? 'ETB',
      direction: json['direction'] as String? ?? 'unknown',
      type: json['type'] as String? ?? 'other',
      transactionDate: DateTime.tryParse(json['transactionDate'] as String? ?? '') ?? DateTime.now(),
      accountOwner: json['accountOwner'] as String?,
      sourceAccount: json['sourceAccount'] as String?,
      destinationAccount: json['destinationAccount'] as String?,
      counterpartyName: json['counterpartyName'] as String?,
      counterpartyAccount: json['counterpartyAccount'] as String?,
      merchant: json['merchant'] as String?,
      payer: json['payer'] as String?,
      maskedAccount: json['maskedAccount'] as String?,
      description: json['description'] as String?,
      feeMinor: (json['feeMinor'] as num?)?.toInt(),
      vatAmountMinor: (json['vatAmountMinor'] as num?)?.toInt(),
      vatPercent: (json['vatPercent'] as num?)?.toInt(),
      additionalFeesMinor: (json['additionalFeesMinor'] as num?)?.toInt(),
      totalDeductedMinor: (json['totalDeductedMinor'] as num?)?.toInt(),
      totalCreditedMinor: (json['totalCreditedMinor'] as num?)?.toInt(),
      availableBalanceMinor: (json['availableBalanceMinor'] as num?)?.toInt(),
      receiptUrl: json['receiptUrl'] as String?,
      destinationBank: json['destinationBank'] as String?,
      channel: json['channel'] as String?,
      totalFeesMinor: (json['totalFeesMinor'] as num?)?.toInt(),
      validationStatus: json['validationStatus'] as String? ?? 'valid',
      rawMessage: json['rawMessage'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      suggestedCategory: json['suggestedCategory'] as String?,
      receivedAt: json['receivedAt'] != null
          ? DateTime.tryParse(json['receivedAt'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  factory SmsTransaction.fromParsed(ParsedSmsTransaction parsed, String id,
      {String? nativeQueueKey, String? reviewReason, bool needsManualReview = false}) {
    final dirStr = _directionToString(parsed.direction);
    final typeStr = _typeToString(parsed.type);
    final defaultClassification = _inferInitialClassification(dirStr, typeStr);
    return SmsTransaction(
      id: id,
      provider: parsed.provider,
      notificationFormat: parsed.notificationFormat,
      senderId: parsed.senderId,
      transactionReference: parsed.transactionReference,
      amountMinor: parsed.amountMinor,
      currency: parsed.currency,
      direction: dirStr,
      type: typeStr,
      transactionDate: parsed.transactionDate,
      accountOwner: parsed.accountOwner,
      sourceAccount: parsed.sourceAccount,
      destinationAccount: parsed.destinationAccount,
      counterpartyName: parsed.counterpartyName,
      counterpartyAccount: parsed.counterpartyAccount,
      merchant: parsed.merchant ?? parsed.counterpartyName,
      payer: parsed.payer,
      maskedAccount: parsed.maskedAccount ?? parsed.sourceAccount ?? parsed.destinationAccount,
      description: parsed.description,
      feeMinor: parsed.feeMinor,
      vatAmountMinor: parsed.vatAmountMinor,
      vatPercent: parsed.vatPercent,
      additionalFeesMinor: parsed.additionalFeesMinor,
      totalDeductedMinor: parsed.totalDeductedMinor,
      totalCreditedMinor: parsed.totalCreditedMinor,
      availableBalanceMinor: parsed.availableBalanceMinor,
      receiptUrl: parsed.receiptUrl,
      destinationBank: parsed.destinationBank,
      channel: parsed.channel,
      totalFeesMinor: parsed.totalFeesMinor ??
          _computeTotalFees(parsed.feeMinor, parsed.vatAmountMinor, parsed.additionalFeesMinor),
      validationStatus: parsed.validationStatus,
      rawMessage: null,
      confidence: parsed.confidence,
      suggestedCategory: _suggestCategory(parsed),
      classification: defaultClassification,
      processingStatus: needsManualReview ? 'needs_review' : 'pending_review',
      reviewReason: reviewReason,
      needsManualReview: needsManualReview,
      nativeQueueKey: nativeQueueKey,
      receivedAt: parsed.receivedAt,
      createdAt: DateTime.now(),
    );
  }

  static String _inferInitialClassification(String direction, String type) {
    if (type == 'refund') return SmsClassification.refund.dbValue;
    if (type == 'reversal') return SmsClassification.reversal.dbValue;
    if (type == 'ownTransfer') return SmsClassification.ownTransfer.dbValue;
    // Incoming bank transfers must NOT automatically become salary.
    if (direction == 'credit') return SmsClassification.unknown.dbValue;
    if (direction == 'debit' && type == 'moneyTransfer') {
      return SmsClassification.unknown.dbValue;
    }
    if (direction == 'debit') return SmsClassification.expense.dbValue;
    return SmsClassification.unknown.dbValue;
  }

  static int? _computeTotalFees(int? fee, int? vat, int? other) {
    if (fee == null && vat == null && other == null) return null;
    return (fee ?? 0) + (vat ?? 0) + (other ?? 0);
  }

  static String _directionToString(SmsTransactionDirection d) {
    switch (d) {
      case SmsTransactionDirection.credit:
        return 'credit';
      case SmsTransactionDirection.debit:
        return 'debit';
      case SmsTransactionDirection.unknown:
        return 'unknown';
    }
  }

  static String _typeToString(SmsTransactionType t) {
    switch (t) {
      case SmsTransactionType.moneyTransfer:
        return 'moneyTransfer';
      case SmsTransactionType.cashWithdrawal:
        return 'cashWithdrawal';
      case SmsTransactionType.cashDeposit:
        return 'cashDeposit';
      case SmsTransactionType.bankCharge:
        return 'bankCharge';
      case SmsTransactionType.serviceFee:
        return 'serviceFee';
      case SmsTransactionType.refund:
        return 'refund';
      case SmsTransactionType.reversal:
        return 'reversal';
      case SmsTransactionType.failedTransaction:
        return 'failedTransaction';
      case SmsTransactionType.pendingTransaction:
        return 'pendingTransaction';
      case SmsTransactionType.income:
        return 'income';
      case SmsTransactionType.other:
        return 'other';
    }
  }

  static String? _suggestCategory(ParsedSmsTransaction parsed) {
    // Never auto-classify transfers as consumption. Mark as Transfer/Unknown.
    if (parsed.type == SmsTransactionType.moneyTransfer) return 'Transfer';
    if (parsed.type == SmsTransactionType.income) return 'Income';
    if (parsed.type == SmsTransactionType.bankCharge || parsed.type == SmsTransactionType.serviceFee) return 'Bank Charges';
    if (parsed.direction == SmsTransactionDirection.credit) return 'Transfer';
    return 'Other';
  }

  String get displayAmount {
    final money = Money.fromMinor(amountMinor, currency);
    final sign = direction == 'debit' ? '-' : '+';
    return '$sign ${money.toDisplayString(symbol: '', fractionDigits: 2)} $currency';
  }

  @override
  String toString() => 'SmsTransaction(id: $id, provider: $provider, amount: $amountMinor $currency, direction: $direction, ref: $transactionReference)';
}
