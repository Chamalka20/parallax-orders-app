import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parallax_orders/core/state/view_state.dart';

/// Shows a spinner, an error with Retry, or [builder] with the loaded data.
/// Usage: ViewStateBuilder<DashboardCubit, DashboardStats>(...)
class ViewStateBuilder<C extends StateStreamable<ViewState<T>>, T>
    extends StatelessWidget {
  const ViewStateBuilder({
    super.key,
    required this.builder,
    required this.onRetry,
  });

  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, ViewState<T>>(
      builder: (context, state) => switch (state) {
        ViewLoading<T>() => const Center(child: CircularProgressIndicator()),
        ViewFailure<T>(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(
                      onPressed: onRetry, child: const Text('Retry')),
                ],
              ),
            ),
          ),
        ViewLoaded<T>(:final data) => builder(context, data),
      },
    );
  }
}
