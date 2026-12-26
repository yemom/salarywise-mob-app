import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/features/sms_integration/telebirr_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';

void main() {
  group('TelebirrSmsParser', () {
    final parser = TelebirrSmsParser();

    const sample = "Dear YEMOMESHEST  DEMEKE\r\nYou have transferred ETB 435.00 to Kaleab Ashenafi(**** 2147)  on 20/08/2025 13:46:27. Your transaction number is DAK5SQXMJ2. The service fee is  ETB 1.74 and  15% VAT on the service fee is ETB 0.26. Your current E-Money Account balance is ETB 87.19.\r\nThank you for using telebirr\r\nEthio telecom";

    test('parses verified Telebirr transfer SMS', () {
      expect(parser.supports('127', sample), isTrue);

      final result = parser.parse('127', sample);
      expect(result, isNotNull);
      final tx = result!;

      expect(tx.provider, 'telebirr');
      expect(tx.direction, SmsTransactionDirection.debit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.amountMinor, 43500); // 435.00 ETB
      expect(tx.transactionReference, 'DAK5SQXMJ2');
      expect(tx.merchant, 'Kaleab Ashenafi');
      expect(tx.maskedAccount, '**** 2147');
      expect(tx.feeMinor, 174); // 1.74
      expect(tx.vatPercent, 15);
      expect(tx.vatAmountMinor, 26); // 0.26
      expect(tx.totalDeductedMinor, 43700); // 435.00 + 1.74 + 0.26 = 437.00
      expect(tx.availableBalanceMinor, 8719); // 87.19
      expect(tx.currency, 'ETB');
      expect(tx.transactionDate.year, 2025);
      expect(tx.transactionDate.month, 8);
      expect(tx.transactionDate.day, 20);
      expect(tx.confidence, greaterThanOrEqualTo(0.8));
      expect(parser.validate(tx), isTrue);
    });

    test('calculates total deducted as amount + fee + VAT', () {
      final tx = parser.parse('127', sample)!;
      expect(tx.totalDeductedMinor, tx.amountMinor + (tx.feeMinor ?? 0) + (tx.vatAmountMinor ?? 0));
    });

    test('rejects unrelated SMS', () {
      expect(parser.supports('127', 'Your OTP is 123456'), isFalse);
      expect(parser.parse('127', 'Hello world'), isNull);
    });

    test('parses different amount and recipient', () {
      const other = "Dear TEST USER\r\nYou have transferred ETB 1,250.50 to John Doe(**** 9999)  on 01/02/2026 09:05:00. Your transaction number is ABC123XYZ. The service fee is  ETB 5.00 and  15% VAT on the service fee is ETB 0.75. Your current E-Money Account balance is ETB 2,000.00.\r\nThank you for using telebirr\r\nEthio telecom";
      final tx = parser.parse('Telebirr', other);
      expect(tx, isNotNull);
      expect(tx!.amountMinor, 125050);
      expect(tx.merchant, 'John Doe');
      expect(tx.transactionReference, 'ABC123XYZ');
      expect(tx.feeMinor, 500);
      expect(tx.vatAmountMinor, 75);
      expect(tx.totalDeductedMinor, 125625); // 1250.50 + 5.00 + 0.75
      expect(tx.availableBalanceMinor, 200000);
      expect(parser.validate(tx), isTrue);
    });
  });
}
