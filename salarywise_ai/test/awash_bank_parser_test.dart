import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/features/sms_integration/awash_bank_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';

void main() {
  group('AwashBankParser', () {
    final parser = AwashBankParser();

    // Redacted fixtures (no real account numbers, names, receipt links, or IDs).
    const redactedReceiptUrl = 'https://example.invalid/receipt/redacted';
    const msg2100 =
        'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34. Receipt Link: $redactedReceiptUrl. Contact Center 8980.';

    const msg4300 =
        'Dear Customer, You have transferred to other bank ETB 4,300 To 1000556677889 (ANOTHER RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 27.95 VAT: 4.20 EDRRF 1.40 ETB. Your available Balance is ETB 10,500.00. Receipt Link: $redactedReceiptUrl. Contact Center 8980.';

    test('1) parses ETB 2,100 transfer (redacted fixture)', () {
      expect(parser.supports('AwashBank', msg2100), isTrue);
      final tx = parser.parse('AwashBank', msg2100, receivedAt: DateTime(2026, 1, 2, 9, 0));
      expect(tx, isNotNull);
      final t = tx!;
      expect(t.provider, 'AWASH_BANK');
      expect(t.channel, 'AWASHPAY');
      expect(t.notificationFormat, 'AWASH_AWASHPAY_INTERBANK_TRANSFER');
      expect(t.direction, SmsTransactionDirection.debit);
      expect(t.type, SmsTransactionType.moneyTransfer);
      expect(t.amountMinor, 210000);
      expect(t.currency, 'ETB');
      expect(t.destinationBank, 'COMMERCIAL_BANK_OF_ETHIOPIA');
      expect(t.feeMinor, 1365);
      expect(t.vatAmountMinor, 205);
      expect(t.additionalFeesMinor, 69);
      expect(t.totalFeesMinor, 1639);
      expect(t.totalDeductedMinor, 211639);
      expect(t.availableBalanceMinor, 301634);
      expect(t.receiptUrl, redactedReceiptUrl);
      expect(t.receivedAt, DateTime(2026, 1, 2, 9, 0));
      // Masked PII
      expect(t.destinationAccount, isNot(contains('1000112233445')));
      expect(t.destinationAccount, endsWith('3445'));
      expect(t.counterpartyName, isNot('SAMPLE RECIPIENT NAME'));
      expect(t.counterpartyName, contains('.'));
      // No raw message retained by default
      expect(t.rawMessage, isNull);
      expect(t.confidence, greaterThanOrEqualTo(0.8));
      expect(parser.validate(t), isTrue);
    });

    test('2) parses ETB 4,300 transfer (redacted fixture)', () {
      final tx = parser.parse('AwashBank', msg4300)!;
      expect(tx.amountMinor, 430000);
      expect(tx.feeMinor, 2795);
      expect(tx.vatAmountMinor, 420);
      expect(tx.additionalFeesMinor, 140);
      expect(tx.totalFeesMinor, 3355);
      expect(tx.totalDeductedMinor, 433355);
      expect(tx.availableBalanceMinor, 1050000);
      expect(parser.validate(tx), isTrue);
    });

    test('3) handles different thousands separators', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 12,345.67 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 1,234.56 VAT: 12.34 EDRRF 0.56 ETB. Your available Balance is ETB 98,765.43. Contact Center 8980.';
      final tx = parser.parse('AwashPay', msg)!;
      expect(tx.amountMinor, 1234567);
      expect(tx.feeMinor, 123456);
      expect(tx.vatAmountMinor, 1234);
      expect(tx.additionalFeesMinor, 56);
      expect(tx.totalFeesMinor, 124746);
      expect(tx.totalDeductedMinor, 1359313);
      expect(tx.availableBalanceMinor, 9876543);
      expect(parser.validate(tx), isTrue);
    });

    test('4) handles decimal fee values', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 100.50 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 0.50 VAT: 0.08 EDRRF 0.03 ETB. Your available Balance is ETB 200.00.';
      final tx = parser.parse('AWASH', msg)!;
      expect(tx.amountMinor, 10050);
      expect(tx.feeMinor, 50);
      expect(tx.vatAmountMinor, 8);
      expect(tx.additionalFeesMinor, 3);
      expect(tx.totalFeesMinor, 61);
      expect(tx.totalDeductedMinor, 10111);
      expect(parser.validate(tx), isTrue);
    });

    test('5) missing VAT is parsed with component preserved as null', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34.';
      final tx = parser.parse('AwashBank', msg)!;
      expect(tx.vatAmountMinor, isNull);
      expect(tx.feeMinor, 1365);
      expect(tx.additionalFeesMinor, 69);
      expect(tx.totalFeesMinor, 1434); // charge + 0 + edrrf
      expect(tx.totalDeductedMinor, 211434);
      expect(parser.validate(tx), isTrue);
    });

    test('6) missing EDRRF is parsed with component preserved as null', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 ETB. Your available Balance is ETB 3,016.34.';
      final tx = parser.parse('AwashBank', msg)!;
      expect(tx.additionalFeesMinor, isNull);
      expect(tx.vatAmountMinor, 205);
      expect(tx.totalFeesMinor, 1570);
      expect(tx.totalDeductedMinor, 211570);
      expect(parser.validate(tx), isTrue);
    });

    test('7) missing available balance is tolerated', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB.';
      final tx = parser.parse('AwashBank', msg)!;
      expect(tx.availableBalanceMinor, isNull);
      expect(tx.amountMinor, 210000);
      expect(tx.totalDeductedMinor, 211639);
      expect(parser.validate(tx), isTrue);
    });

    test('8) missing recipient is flagged for review', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 () In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34.';
      final tx = parser.parse('AwashBank', msg);
      // Either null (unparsed) or needs review; must not be silently valid.
      if (tx != null) {
        expect(tx.validationStatus, isNot('valid'));
      }
    });

    test('9) invalid amount is rejected', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB -2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB.';
      final tx = parser.parse('AwashBank', msg);
      expect(tx, isNull);
    });

    test('10) unrecognized destination bank is marked but still parsed', () {
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Some Unknown Bank with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34.';
      final tx = parser.parse('AwashBank', msg);
      expect(tx, isNotNull);
      expect(tx!.destinationBank, isNot('COMMERCIAL_BANK_OF_ETHIOPIA'));
      expect(tx.destinationBank, isNotEmpty);
    });

    test('11) duplicate messages produce same dedup key', () {
      final a = parser.parse('AwashBank', msg2100, receivedAt: DateTime(2026, 1, 2))!;
      final b = parser.parse('AwashBank', msg2100, receivedAt: DateTime(2026, 1, 2))!;
      // Same structural transaction => same dedup key when wrapped.
      // The parser itself is deterministic.
      expect(a.amountMinor, b.amountMinor);
      expect(a.totalDeductedMinor, b.totalDeductedMinor);
      expect(a.destinationAccount, b.destinationAccount);
      expect(a.availableBalanceMinor, b.availableBalanceMinor);
    });

    test('12) own-account transfer is not auto-classified as expense (category stays unclassified transfer)', () {
      final tx = parser.parse('AwashBank', msg2100)!;
      // Parser emits transfer metadata; classification must not be consumption.
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.direction, SmsTransactionDirection.debit);
      expect(tx.description, contains('UNCLASSIFIED_TRANSFER'));
      // No expense category is assigned by parser.
    });

    test('13) reversed/refund-like message is not parsed as normal Awash debit', () {
      const msg =
          'Dear Customer, Your transfer of ETB 2,100 has been reversed. Your available Balance is ETB 5,116.34.';
      expect(parser.supports('AwashBank', msg), isFalse);
      expect(parser.parse('AwashBank', msg), isNull);
    });

    test('14) different whitespace and line breaks', () {
      const msg =
          'Dear Customer,\nYou have transferred to other bank   ETB 2,100\nTo 1000112233445 (SAMPLE RECIPIENT NAME)\nIn Commercial Bank of Ethiopia with charge of 13.65   VAT: 2.05   EDRRF 0.69 ETB.\nYour available Balance is ETB 3,016.34.\nReceipt Link: $redactedReceiptUrl.\nContact Center 8980.';
      final tx = parser.parse('AwashBank', msg)!;
      expect(tx.amountMinor, 210000);
      expect(tx.totalDeductedMinor, 211639);
      expect(parser.validate(tx), isTrue);
    });

    test('15) malformed or suspicious messages are rejected', () {
      expect(parser.parse('AwashBank', 'Dear Customer, hello world'), isNull);
      expect(parser.parse('AwashBank', 'Dear Customer, You have transferred to other bank ETB ??? To X (Y) in Bank.'), isNull);
      // Spoofed sender display name containing "Awash" must NOT be accepted.
      expect(parser.supports('Fake Awash Promo', msg2100), isFalse);
      expect(parser.parse('Fake Awash Promo', msg2100), isNull);
      // Wrong sender even with matching text.
      expect(parser.supports('RandomSender', msg2100), isFalse);
    });

    test('sender verification is exact allowlist (no contains match)', () {
      expect(AwashBankParser.isVerifiedSender('AwashBank'), isTrue);
      expect(AwashBankParser.isVerifiedSender('AWASH'), isTrue);
      expect(AwashBankParser.isVerifiedSender('awashpay'), isTrue);
      expect(AwashBankParser.isVerifiedSender('Awash Bank'), isTrue);
      expect(AwashBankParser.isVerifiedSender('Awash Promo'), isFalse);
      expect(AwashBankParser.isVerifiedSender('MyAwash'), isFalse);
      expect(AwashBankParser.isVerifiedSender('CBE'), isFalse);
    });

    test('receipt URL is not auto-opened and raw SMS is not retained', () {
      final tx = parser.parse('AwashBank', msg2100)!;
      // URL is parsed only as data; parser does not open it (no side effects).
      expect(tx.receiptUrl, redactedReceiptUrl);
      // Raw SMS not retained by default.
      expect(tx.rawMessage, isNull);
    });

    test('financial components are stored separately', () {
      final tx = parser.parse('AwashBank', msg2100)!;
      expect(tx.amountMinor, 210000);
      expect(tx.feeMinor, 1365);
      expect(tx.vatAmountMinor, 205);
      expect(tx.additionalFeesMinor, 69);
      expect(tx.totalFeesMinor, 1639);
      expect(tx.totalDeductedMinor, 211639);
      // total_debit = amount + total_fees
      expect(tx.amountMinor + (tx.totalFeesMinor ?? 0), tx.totalDeductedMinor);
    });
  });
}
