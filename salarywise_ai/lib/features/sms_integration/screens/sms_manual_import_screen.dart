import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../parser_registry.dart';
import '../sms_integration_providers.dart';
import '../sms_transaction.dart';
import '../../../core/providers/core_providers.dart';
import '../sms_transaction_store.dart';
import 'package:uuid/uuid.dart';

/// Manual SMS import (paste/share fallback).
/// Allows importing transactions without RECEIVE_SMS permission.
class SmsManualImportScreen extends ConsumerStatefulWidget {
  const SmsManualImportScreen({super.key});

  @override
  ConsumerState<SmsManualImportScreen> createState() => _SmsManualImportScreenState();
}

class _SmsManualImportScreenState extends ConsumerState<SmsManualImportScreen> {
  final _controller = TextEditingController();
  final _senderController = TextEditingController(text: '127');
  String? _status;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _senderController.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final text = _controller.text.trim();
    final sender = _senderController.text.trim().isEmpty ? 'MANUAL' : _senderController.text.trim();
    if (text.isEmpty) {
      setState(() => _status = 'Paste an SMS message first.');
      return;
    }
    setState(() { _busy = true; _status = null; });
    try {
      final registry = SmsParserRegistry();
      final parser = registry.find(sender, text);
      if (parser == null) {
        setState(() => _status = 'No supported parser matched this message. Check the sender/format.');
        return;
      }
      final parsed = parser.parse(sender, text, receivedAt: DateTime.now());
      if (parsed == null) {
        setState(() => _status = 'Message recognized but could not be parsed.');
        return;
      }
      if (!parser.validate(parsed)) {
        setState(() => _status = 'Parsed but failed validation. Please review the message.');
      }
      final pending = SmsTransaction.fromParsed(parsed, const Uuid().v4());
      final added = await SmsTransactionStore.instance.addIfUnique(pending, db: ref.read(databaseProvider));
      ref.read(refreshPendingSmsProvider.notifier).state++;
      setState(() => _status = added
          ? 'Imported for review (${parsed.provider}). Open Pending Review to confirm.'
          : 'Duplicate transaction was not imported.');
      if (added) _controller.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Manual SMS import')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Paste a financial SMS message to import it without granting SMS permission. Parsing happens locally on your device.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _senderController,
            decoration: const InputDecoration(labelText: 'Sender ID (optional)', hintText: 'e.g. 127, CBE, Telebirr'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 6,
            maxLines: 12,
            decoration: const InputDecoration(
              labelText: 'SMS message',
              hintText: 'Paste the full SMS here',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _import,
            child: Text(_busy ? 'Importing...' : 'Parse & import'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.stitchBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_status!),
            ),
          ],
        ],
      ),
    );
  }
}
