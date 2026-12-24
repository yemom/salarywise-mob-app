import 'dart:math' as math;

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/ai_assistant/domain/financial_intelligence_engine.dart';

/// A message in the AI assistant conversation.
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

/// Context the chatbot answers from - always real records.
class ChatbotContext {
  final List<IncomeData> income;
  final List<Expense> expenses;
  final List<ExpenseCategory> categories;
  final List<Saving> savings;
  final List<SavingsGoal> goals;
  final FinancialAnalysisResult analysis;
  final String currency;
  final DateTime now;

  const ChatbotContext({
    required this.income,
    required this.expenses,
    required this.categories,
    required this.savings,
    required this.goals,
    required this.analysis,
    required this.currency,
    required this.now,
  });
}

/// Offline financial chatbot.
///
/// Answers natural-language questions by retrieving actual records and
/// performing local calculations. Works without internet.
class ChatbotEngine {
  ChatbotEngine._();

  /// Answer [question] using [context]. Always returns a grounded answer.
  static String answer(String question, ChatbotContext context) {
    final q = question.toLowerCase().trim();
    final currency = context.currency;
    final analysis = context.analysis;

    // Remaining money.
    if (_matches(q, ['remaining', 'left', 'balance', 'have']) &&
        !_matches(q, ['biggest', 'spend on'])) {
      return 'Your remaining balance this month is '
          '${_fmt(analysis.availableBalance, currency)}, after '
          '${_fmt(analysis.totalExpenses, currency)} in expenses and '
          '${_fmt(analysis.totalIncome, currency)} in income.';
    }

    // Spent this month.
    if (_matches(q, ['spent', 'spend', 'spending']) &&
        !_matches(q, ['food', 'transport', 'biggest', 'most'])) {
      return 'You have spent ${_fmt(analysis.totalExpenses, currency)} this '
          'month across ${context.expenses.length} recorded expense(s). '
          'That is about ${_fmt(analysis.averageDailySpending, currency)} per day.';
    }

    // Biggest expense.
    if (_matches(q, ['biggest', 'largest', 'most', 'highest'])) {
      if (analysis.categorySpending.isEmpty) {
        return 'No expenses recorded this month yet.';
      }
      final top = analysis.categorySpending.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return 'Your biggest spending category is ${top.first.key} at '
          '${_fmt(top.first.value, currency)} this month.';
    }

    // Category-specific spend, e.g. "how much do I spend on food".
    for (final category in context.categories) {
      if (q.contains(category.name.toLowerCase())) {
        final amount = analysis.categorySpending[category.name] ?? 0;
        return 'You have spent ${_fmt(amount, currency)} on ${category.name} '
            'this month.';
      }
    }

    // Affordability.
    if (_matches(q, ['afford', 'can i buy', 'buy'])) {
      final amount = _extractAmount(q);
      if (amount != null) {
        final canAfford = analysis.availableBalance >= amount;
        return canAfford
            ? 'Yes - your remaining balance is '
                '${_fmt(analysis.availableBalance, currency)}, which covers '
                '${_fmt(amount, currency)}. Just remember your forecasted '
                'end-of-month balance is '
                '${_fmt(analysis.predictedEndBalance, currency)}.'
            : 'Probably not - your remaining balance is '
                '${_fmt(analysis.availableBalance, currency)} and the purchase '
                'costs ${_fmt(amount, currency)}.';
      }
      return 'Tell me the price and I will check it against your balance of '
          '${_fmt(analysis.availableBalance, currency)}.';
    }

    // How much should I save.
    if (_matches(q, ['save', 'saving']) && _matches(q, ['how much', 'should'])) {
      return 'Based on your income and essential expenses, aim to save part of '
          'your ${_fmt(math.max(0, analysis.availableBalance), currency)} '
          'remaining balance. Check the Savings tab for personalized '
          'recommendations with exact amounts.';
    }

    // Why am I spending too much.
    if (_matches(q, ['why', 'too much', 'overspend'])) {
      final insights = analysis.insights
          .where((i) => i.severity >= 2)
          .map((i) => '- ${i.message}')
          .join('\n');
      final paceInfo = insights.isEmpty
          ? 'No unusual patterns detected yet.'
          : insights;
      return 'Here is what the analysis found:\n$paceInfo';
    }

    // Salary finish / depletion.
    if (_matches(q, ['salary finish', 'run out', 'runout', 'deplete',
        'when will my money', 'when will my salary'])) {
      final depletion = analysis.predictedDepletionDate;
      if (depletion != null) {
        return 'At your current spending rate, your remaining balance could be '
            'gone around ${depletion.day}/${depletion.month}/${depletion.year}. '
            'Your average daily spending is '
            '${_fmt(analysis.averageDailySpending, currency)}.';
      }
      return 'Based on your current pace, your balance of '
          '${_fmt(analysis.availableBalance, currency)} should last '
          '${analysis.forecast.remainingDays} more day(s) until your next salary. '
          'Forecast confidence: ${analysis.forecast.confidence.label}.';
    }

    // Predict next month expenses.
    if (_matches(q, ['predict', 'next month', 'forecast'])) {
      return 'Your forecasted remaining expenses this period are '
          '${_fmt(analysis.predictedExpenses, currency)}, with an expected '
          'end-of-period balance of '
          '${_fmt(analysis.predictedEndBalance, currency)}. This is based on '
          'your average daily spending of '
          '${_fmt(analysis.averageDailySpending, currency)} '
          '(${analysis.forecast.isPreliminary ? "preliminary - add more history for accuracy" : "confidence: ${analysis.forecast.confidence.label}"}).';
    }

    // How to reduce spending.
    if (_matches(q, ['reduce', 'cut', 'lower'])) {
      if (analysis.categorySpending.isEmpty) {
        return 'Record some expenses first and I will find where you can cut.';
      }
      final sorted = analysis.categorySpending.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final top = sorted.first;
      final cut = (top.value * 0.25).round();
      return 'Your largest category is ${top.key} at '
          '${_fmt(top.value, currency)}. Cutting it by 25% would save '
          '${_fmt(cut, currency)} per month.';
    }

    // Compare months.
    if (_matches(q, ['compare', 'previous month', 'last month'])) {
      final c = analysis.comparison;
      return 'This month: ${_fmt(c.currentExpenses, currency)} spent, '
          '${_fmt(c.currentIncome, currency)} income.\n'
          'Last month: ${_fmt(c.previousExpenses, currency)} spent, '
          '${_fmt(c.previousIncome, currency)} income.\n'
          'Expenses changed by ${c.expenseChangePercent}%.';
    }

    // Summary / help fallback.
    if (_matches(q, ['summary', 'overview', 'status'])) {
      return analysis.summary;
    }

    // Default: give the summary plus what I can answer.
    return '${analysis.summary}\n\nTry asking: "What is my biggest expense?", '
        '"When will my salary finish?", "How much did I spend on food?", or '
        '"Compare my current month with the previous month".';
  }

  static bool _matches(String q, List<String> keywords) {
    return keywords.any(q.contains);
  }

  /// Extract a number from text, e.g. "can I afford a 15000 laptop".
  static int? _extractAmount(String q) {
    final match = RegExp(r'(\d[\d,]*(?:\.\d{1,2})?)').firstMatch(q);
    if (match == null) return null;
    final raw = match.group(1)!.replaceAll(',', '');
    final value = double.tryParse(raw);
    if (value == null) return null;
    return (value * 100).round(); // minor units
  }

  static String _fmt(int minor, String currency) {
    return Money.fromMinor(minor, currency)
        .toDisplayString(symbol: '$currency ', fractionDigits: 2);
  }
}
