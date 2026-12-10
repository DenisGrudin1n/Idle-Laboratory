import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/helper/get_it_service_locator.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/statistics/expand/statistics_expand_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/statistics/statistics_row.dart';

class StatisticsExpandableRow extends StatelessWidget {
  const StatisticsExpandableRow({
    required this.label,
    required this.value,
    required this.children,
    this.isMobile = true,
    this.initiallyExpanded = false,
    super.key,
  });

  final String label;
  final String value;
  final List<StatisticsRow> children;
  final bool isMobile;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StatisticsExpandBloc>()
        ..add(StatisticsExpandEvent.seed(expanded: initiallyExpanded)),
      child: _StatisticsExpandableRowBody(
        label: label,
        value: value,
        isMobile: isMobile,
        children: children,
      ),
    );
  }
}

class _StatisticsExpandableRowBody extends StatelessWidget {
  const _StatisticsExpandableRowBody({
    required this.label,
    required this.value,
    required this.isMobile,
    required this.children,
  });

  final String label;
  final String value;
  final bool isMobile;
  final List<StatisticsRow> children;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return BlocSelector<StatisticsExpandBloc, StatisticsExpandState, bool>(
      selector: (state) => state.expanded,
      builder: (context, expanded) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: children.isEmpty
                  ? null
                  : () => context.read<StatisticsExpandBloc>().add(const StatisticsExpandEvent.toggle()),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: EdgeInsets.only(bottom: isMobile ? 6 : 8),
                child: Row(
                  children: [
                    if (children.isNotEmpty)
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.expand_more,
                          size: isMobile ? 18 : 22,
                          color: color.primaryText,
                        ),
                      )
                    else
                      SizedBox(width: isMobile ? 18 : 22),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(label, style: context.styles.statsLabel(isMobile: isMobile)),
                    ),
                    Text(value, style: context.styles.statsValue(isMobile: isMobile)),
                  ],
                ),
              ),
            ),
            if (expanded)
              ...children.map(
                (child) => StatisticsRow(
                  label: child.label,
                  value: child.value,
                  isMobile: isMobile,
                  indent: true,
                ),
              ),
          ],
        );
      },
    );
  }
}
