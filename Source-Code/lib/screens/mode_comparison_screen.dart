import 'package:material_ui/material_ui.dart';

import '../core/cost_estimator.dart';
import '../core/formatters.dart';
import '../models/app_settings.dart';
import '../models/office_visit.dart';

class ModeComparisonScreen extends StatelessWidget {
  const ModeComparisonScreen({
    super.key,
    required this.options,
    required this.currency,
    required this.distanceKm,
    required this.distanceUnit,
  });

  final List<ModeComparisonOption> options;
  final CurrencyOption currency;
  final double distanceKm;
  final DistanceUnit distanceUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lowest = options.isEmpty
        ? 0.0
        : options.first.estimate.totalEstimatedCost;
    final highest = options.isEmpty
        ? 1.0
        : options.last.estimate.totalEstimatedCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Compare Travel Modes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total trip distance: ${Formatters.distance(distanceKm, distanceUnit)}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estimated using relative multipliers from your base rate/km.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...options.map((option) {
            final total = option.estimate.totalEstimatedCost;
            final delta = total - lowest;
            final ratio = highest <= 0 ? 0.0 : (total / highest).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: option.isCheapest
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            child: Icon(
                              option.mode.icon,
                              size: 20,
                              color: option.isCheapest
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      option.mode.label,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    if (option.isCheapest) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Cheapest',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color:
                                                    scheme.onPrimaryContainer,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${Formatters.currency(option.ratePerKm, currency)} / km',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.currency(total, currency),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: option.isCheapest
                                      ? scheme.primary
                                      : null,
                                ),
                              ),
                              if (!option.isCheapest)
                                Text(
                                  '+${Formatters.currency(delta, currency)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          color: option.isCheapest
                              ? scheme.primary
                              : scheme.secondary,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Travel: ${Formatters.currency(option.estimate.travelCost, currency)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(context).pop<TransportMode>(
                                  option.mode,
                                ),
                            child: const Text('Apply Mode'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
