import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/debug/rebuild_profiler_bloc.dart';
import 'package:idle_laboratory/core/helper/get_it_service_locator.dart';

/// Floating debug panel showing top rebuild offenders for the current second.
class RebuildProfilerOverlay extends StatelessWidget {
  const RebuildProfilerOverlay({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;

    return BlocProvider(
      create: (_) => getIt<RebuildProfilerBloc>()..add(const RebuildProfilerEvent.started()),
      child: Stack(
        children: [
          child,
          Positioned(
            left: 8,
            bottom: 8,
            child: IgnorePointer(
              child: Material(
                color: Colors.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: DefaultTextStyle(
                    style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'monospace'),
                    child: BlocSelector<RebuildProfilerBloc, RebuildProfilerState, Map<String, int>>(
                      selector: (state) => state.counts,
                      builder: (context, counts) {
                        final ranked = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                        final top = ranked.take(8).toList();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Rebuilds / sec',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            if (top.isEmpty) const Text('  (none yet)'),
                            for (final entry in top)
                              Text('${entry.value.toString().padLeft(4)}  ${entry.key}'),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
