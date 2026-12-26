import 'awash_bank_parser.dart';
import 'cbe_interbank_parser.dart';
import 'cbe_parser.dart';
import 'sms_parser.dart';
import 'telebirr_parser.dart';

/// Registry of available SMS parsers.
///
/// Parsers are tried in registration order. The first parser whose
/// [FinancialSmsParser.supports] returns true for a given sender/message is used.
class SmsParserRegistry {
  SmsParserRegistry() {
    _parsers.add(TelebirrSmsParser());
    // Dedicated Awash parser before generic CBE interbank matcher so verified
    // Awash-sender messages are attributed to AWASH_BANK (not CBE).
    _parsers.add(AwashBankParser());
    _parsers.add(CbeInterbankParser());
    _parsers.add(CbeSmsParser());
    _parsers.add(_DisabledBankParser('boa', 'Bank of Abyssinia'));
    _parsers.add(_DisabledBankParser('dashen', 'Dashen Bank'));
  }

  final List<FinancialSmsParser> _parsers = [];
  final Set<String> _disabledIds = {};

  List<FinancialSmsParser> get all => List.unmodifiable(_parsers);

  List<FinancialSmsParser> get enabled =>
      _parsers.where((p) => isEnabled(p.providerId)).toList();

  FinancialSmsParser? byId(String providerId) {
    try {
      return _parsers.firstWhere((p) => p.providerId == providerId);
    } on StateError {
      return null;
    }
  }

  FinancialSmsParser? find(String sender, String message) {
    for (final parser in enabled) {
      if (parser.supports(sender, message)) return parser;
    }
    return null;
  }

  void setEnabled(String providerId, bool enabled) {
    if (enabled) {
      _disabledIds.remove(providerId);
    } else {
      _disabledIds.add(providerId);
    }
    final parser = byId(providerId);
    if (parser is _DisabledBankParser) parser.enabled = enabled;
  }

  bool isEnabled(String providerId) {
    if (_disabledIds.contains(providerId)) return false;
    final parser = byId(providerId);
    if (parser == null) return false;
    if (parser is _DisabledBankParser) return parser.enabled;
    return true;
  }

  /// Register a custom parser (e.g. for a new bank adapter).
  void register(FinancialSmsParser parser) {
    _parsers.add(parser);
  }
}

/// Placeholder for bank adapters whose real SMS formats have not yet been
/// verified. Disabled by default - no parsing is attempted.
class _DisabledBankParser implements FinancialSmsParser {
  bool enabled = false;

  final String _id;
  final String _name;

  _DisabledBankParser(this._id, this._name);

  @override
  String get providerId => _id;

  @override
  String get displayName => _name;

  @override
  List<String> get senderIdentifiers => const [];

  @override
  bool supports(String sender, String message) => false;

  @override
  ParsedSmsTransaction? parse(String sender, String message,
          {DateTime? receivedAt}) =>
      null;

  @override
  bool validate(ParsedSmsTransaction transaction) => false;

  @override
  Set<SmsTransactionType> get supportedTransactionTypes => const {};

  @override
  String get currency => 'ETB';

  @override
  double get minConfidence => 0.0;
}
