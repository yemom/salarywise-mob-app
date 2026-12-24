
import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';

/// Displays a monetary amount with income/expense coloring conventions.
class AmountText extends StatelessWidget {
  final int minorUnits;
  final String currencyCode;
  final bool signed;
  final double? fontSize;
  final FontWeight fontWeight;

  const AmountText({
    super.key,
    required this.minorUnits,
    required this.currencyCode,
    this.signed = false,
    this.fontSize,
    this.fontWeight = FontWeight.w700,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = minorUnits >= 0;
    final color = !signed
        ? theme.colorScheme.onSurface
        : positive
            ? const Color(0xFF10B981)
            : theme.colorScheme.error;
    final prefix = signed ? (positive ? '+' : '-') : '';
    return Text(
      '$prefix${Formatters.money(minorUnits.abs(), currencyCode)}',
      style: theme.textTheme.titleMedium?.copyWith(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}
