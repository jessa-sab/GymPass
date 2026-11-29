import 'package:flutter/material.dart';

import '../../services/firestore_errors.dart';
import '../atoms/app_loader.dart';
import 'message_view.dart';

/// Listens to a Firestore stream and shows loading, error, empty or data.
/// Every live list in the app uses this, so all screens behave the same.
class StreamView<T> extends StatefulWidget {
  final Stream<T> Function() stream;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  const StreamView({
    super.key,
    required this.stream,
    required this.builder,
    this.isEmpty,
    this.empty,
  });

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  // Created once, so rebuilding the page does not open a new Firestore listener.
  late final Stream<T> _stream = widget.stream();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MessageView.error(message: friendlyFirestoreMessage(snapshot.error!));
        }
        if (!snapshot.hasData) return const AppLoader();
        final data = snapshot.data as T;
        if (widget.empty != null && (widget.isEmpty?.call(data) ?? false)) {
          return widget.empty!;
        }
        return widget.builder(context, data);
      },
    );
  }
}
