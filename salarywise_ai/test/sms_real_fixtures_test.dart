import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/features/sms_integration/cbe_interbank_parser.dart';
import 'package:salarywise_ai/features/sms_integration/cbe_parser.dart';
import 'package:salarywise_ai/features/sms_integration/identity_resolver.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';
import 'package:salarywise_ai/features/sms_integration/telebirr_parser.dart';

void main() {
  group('Real SMS fixtures', () {
    test('Format A - Telebirr outgoing transfer', () {
      final parser = TelebirrSmsParser();
      const msg = "Dear Esrom\nYou have transferred ETB 435.00 to Kamilat Musema (2519****5211) on 30/09/2026 09:15:41. Your transaction number is DIU19Q2BIZ. The service fee is ETB 1.74 and 15% VAT on the service fee is ETB 0.26. Your current E-Money Account balance is ETB 87.19.";

      expect(parser.supports('127', msg), isTrue);
      final tx = parser.parse('127', msg)!;
      expect(tx.provider, 'telebirr');
      expect(tx.direction, SmsTransactionDirection.debit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.accountOwner, 'Esrom'); // greeting extracted; no profile hardcoded
      expect(tx.counterpartyName, 'Kamilat Musema');
      expect(tx.counterpartyAccount, '2519****5211');
      expect(tx.amountMinor, 43500);
      expect(tx.feeMinor, 174);
      expect(tx.vatAmountMinor, 26);
      expect(tx.vatPercent, 15);
      expect(tx.totalDeductedMinor, 43700); // 435.00 + 1.74 + 0.26
      expect(tx.availableBalanceMinor, 8719);
      expect(tx.transactionDate.year, 2026);
      expect(tx.transactionDate.month, 9);
      expect(tx.transactionDate.day, 30);
      expect(tx.transactionReference, 'DIU19Q2BIZ');
      expect(parser.validate(tx), isTrue);
      expect(tx.confidence, greaterThanOrEqualTo(0.8));
    });

    test('Format B - CBE outgoing account transfer', () {
      final parser = CbeSmsParser();
      const msg = "Dear Esrom Basazinaw Geda You have successfully transferred ETB 950.00 from account 1********2738 to account 1********1045 (Emebet Tiruneh Abegaz). Service charge of ETB 0.50 and VAT(15%) of ETB 0.08 and Disaster Recovery(5%) of 0.03 with total of ETB 950.61. Your current balance is ETB 2,041.70.";

      expect(parser.supports('CBE', msg), isTrue);
      final tx = parser.parse('CBE', msg)!;
      expect(tx.provider, 'cbe');
      expect(tx.direction, SmsTransactionDirection.debit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.accountOwner, 'Esrom Basazinaw Geda');
      expect(tx.sourceAccount, '1********2738');
      expect(tx.destinationAccount, '1********1045');
      expect(tx.counterpartyName, 'Emebet Tiruneh Abegaz');
      expect(tx.amountMinor, 95000);
      expect(tx.feeMinor, 50);
      expect(tx.vatAmountMinor, 8);
      expect(tx.additionalFeesMinor, 3); // Disaster Recovery
      expect(tx.totalDeductedMinor, 95061);
      expect(tx.availableBalanceMinor, 204170);
      expect(tx.transactionReference, isNull); // no reference in message
      expect(parser.validate(tx), isTrue);
      // total validation: 950.00 + 0.50 + 0.08 + 0.03 = 950.61
      expect(95000 + 50 + 8 + 3, 95061);
    });

    test('Format C - CBE interbank outgoing (AwashPay notification format)', () {
      final parser = CbeInterbankParser();
      const msg = "Dear Customer, You have transferred to other bank ETB 2,100 To 1000459596465 (BETELEHEM GETACHEW NURAMO) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34.";

      expect(parser.supports('CBE', msg), isTrue);
      final tx = parser.parse('CBE', msg)!;
      expect(tx.provider, 'cbe');
      expect(tx.notificationFormat, 'CBE_INTERBANK_AWASHPAY');
      expect(tx.direction, SmsTransactionDirection.debit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      // "Dear Customer" is generic - must not become owner name.
      expect(tx.accountOwner, isNull);
      expect(tx.counterpartyName, 'BETELEHEM GETACHEW NURAMO');
      expect(tx.destinationAccount, '1000459596465');
      expect(tx.amountMinor, 210000);
      expect(tx.feeMinor, 1365);
      expect(tx.vatAmountMinor, 205);
      expect(tx.additionalFeesMinor, 69); // EDRRF
      expect(tx.totalDeductedMinor, 211639); // 2100 + 13.65 + 2.05 + 0.69
      expect(tx.availableBalanceMinor, 301634);
      expect(parser.validate(tx), isTrue);
    });

    test('Format D - Telebirr incoming transfer from CBE', () {
      final parser = TelebirrSmsParser();
      const msg = "Dear Esrom, You have received ETB 1,000.00 by transaction number DLP14QG9RJ on 2026-12-25 11:22:14 from Commercial Bank of Ethiopia to your telebirr Account 251934046279 - Esrom Basazinaw Geda. Your current balance is ETB 1,015.31.";

      expect(parser.supports('127', msg), isTrue);
      final tx = parser.parse('127', msg)!;
      expect(tx.provider, 'telebirr');
      expect(tx.direction, SmsTransactionDirection.credit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.accountOwner, 'Esrom Basazinaw Geda'); // from explicit wallet owner
      expect(tx.payer, 'Commercial Bank of Ethiopia');
      expect(tx.counterpartyName, 'Commercial Bank of Ethiopia');
      expect(tx.destinationAccount, '251934046279');
      expect(tx.amountMinor, 100000);
      expect(tx.transactionReference, 'DLP14QG9RJ');
      expect(tx.transactionDate.year, 2026);
      expect(tx.transactionDate.month, 12);
      expect(tx.transactionDate.day, 25);
      expect(tx.transactionDate.hour, 11);
      expect(tx.transactionDate.minute, 22);
      expect(tx.availableBalanceMinor, 101531);
      expect(tx.totalCreditedMinor, 100000);
      expect(parser.validate(tx), isTrue);
    });

    test('Format E - CBE incoming transfer', () {
      final parser = CbeSmsParser();
      const msg = "Dear Esrom Basazinaw Geda You have received ETB 4,000.00 from account 1********9759 (Mulatewa Zegeye Chere) to your account 1********2738. Your current balance is ETB 4,004.31.";

      expect(parser.supports('CBE', msg), isTrue);
      final tx = parser.parse('CBE', msg)!;
      expect(tx.provider, 'cbe');
      expect(tx.direction, SmsTransactionDirection.credit);
      expect(tx.type, SmsTransactionType.moneyTransfer);
      expect(tx.accountOwner, 'Esrom Basazinaw Geda');
      expect(tx.counterpartyName, 'Mulatewa Zegeye Chere');
      expect(tx.sourceAccount, '1********9759');
      expect(tx.destinationAccount, '1********2738');
      expect(tx.amountMinor, 400000);
      expect(tx.availableBalanceMinor, 400431);
      expect(tx.transactionReference, isNull); // must not invent
      expect(parser.validate(tx), isTrue);
    });
  });

  group('IdentityResolver', () {
    test('treats Dear Customer as generic', () {
      const r = IdentityResolver();
      expect(r.isGenericGreeting('Customer'), isTrue);
      expect(r.extractGreetingName('Dear Customer, You have transferred...'), isNull);
    });

    test('extracts real greeting name', () {
      const r = IdentityResolver();
      expect(r.extractGreetingName('Dear Esrom Basazinaw Geda You have received...'), 'Esrom Basazinaw Geda');
      expect(r.extractGreetingName('Dear Esrom, You have received...'), 'Esrom');
    });

    test('matches profile name variations without hardcoding', () {
      const r = IdentityResolver(
        profileFullName: 'Esrom Basazinaw Geda',
        profileNames: ['Esrom'],
      );
      expect(r.matchesProfile('Esrom'), isTrue);
      expect(r.matchesProfile('Esrom Basazinaw Geda'), isTrue);
      expect(r.matchesProfile('Someone Else'), isFalse);
    });
  });

  group('Negative cases', () {
    test('OTP is not a financial transaction', () {
      final parser = TelebirrSmsParser();
      expect(parser.supports('127', 'Your OTP code is 123456'), isFalse);
    });

    test('unknown sender/message not supported', () {
      final parser = CbeSmsParser();
      expect(parser.supports('UNKNOWN', 'Hello there'), isFalse);
      expect(parser.parse('UNKNOWN', 'Hello there'), isNull);
    });

    test('conflicting totals fail validation (CBE)', () {
      final parser = CbeSmsParser();
      const bad = "Dear Esrom Basazinaw Geda You have successfully transferred ETB 950.00 from account 1********2738 to account 1********1045 (Emebet Tiruneh Abegaz). Service charge of ETB 0.50 and VAT(15%) of ETB 0.08 and Disaster Recovery(5%) of 0.03 with total of ETB 999.99. Your current balance is ETB 2,041.70.";
      final tx = parser.parse('CBE', bad)!;
      expect(parser.validate(tx), isFalse);
    });

    test('CBE interbank parser ignores non-matching messages', () {
      final parser = CbeInterbankParser();
      expect(parser.parse('CBE', 'Dear Customer your balance is ETB 100.00'), isNull);
    });
  });
}
