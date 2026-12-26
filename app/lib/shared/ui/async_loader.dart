import 'package:flutter/material.dart';

import 'package:grab_driver/l10n/app_localizations.dart';

/// Runs [load], shows a spinner until it finishes, then shows [builder] with
/// the result. On failure it shows [errorText] and a retry button.
class AsyncLoader<T> extends StatefulWidget {
  const AsyncLoader({
    super.key,
    required this.load,
    required this.errorText,
    required this.builder,
  });

  final Future<T> Function() load;
  final String Function(AppLocalizations l10n) errorText;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncLoader<T>> createState() => _AsyncLoaderState<T>();
}

class _AsyncLoaderState<T> extends State<AsyncLoader<T>> {
  late Future<T> _future = widget.load();

  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return widget.builder(context, snapshot.data as T);
        }

        final l10n = AppLocalizations.of(context);
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.errorText(l10n)),
                TextButton(onPressed: _retry, child: Text(l10n.commonRetry)),
              ],
            ),
          ),
        );
      },
    );
  }
}
