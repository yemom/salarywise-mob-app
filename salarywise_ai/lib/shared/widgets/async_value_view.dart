
import 'package:flutter/material.dart';

/// Renders an AsyncValue with consistent loading/error handling.
class AsyncValueView<T> extends StatelessWidget {
  final AsyncSnapshotLike<T> value;
  final Widget Function(T data) builder;

  const AsyncValueView({super.key, required this.value, required this.builder});

  @override
  Widget build(BuildContext context) {
    if (value.isLoading) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      ));
    }
    if (value.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 40),
              const SizedBox(height: 12),
              Text('Something went wrong: ${value.error}',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    final data = value.data;
    if (data == null) {
      return const SizedBox.shrink();
    }
    return builder(data);
  }
}

/// Minimal async wrapper so widgets stay decoupled from Riverpod internals.
class AsyncSnapshotLike<T> {
  final bool isLoading;
  final Object? error;
  final T? data;

  const AsyncSnapshotLike({required this.isLoading, this.error, this.data});
}
