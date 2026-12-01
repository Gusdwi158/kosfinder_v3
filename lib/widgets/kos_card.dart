import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../models/kos.dart';

/// Kartu ringkas untuk menampilkan informasi satu kos pada daftar beranda.
class KosCard extends StatelessWidget {
  const KosCard({
    super.key,
    required this.kos,
    this.onTap,
  });

  final Kos kos;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeVisual = _typeVisual(kos.type, theme.colorScheme);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: typeVisual.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  typeVisual.icon,
                  color: typeVisual.foregroundColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            kos.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (kos.isFull) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade700,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Penuh',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${kos.area} • ${kos.type}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatRupiahPerMonth(kos.pricePerMonth),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          kos.isFull
                              ? '0 dari ${kos.totalRooms} kamar'
                              : 'Sisa ${kos.availableRooms} dari ${kos.totalRooms} kamar',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: kos.isFull
                                ? Colors.red.shade700
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: kos.isFull
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KosTypeVisual {
  const _KosTypeVisual({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
}

_KosTypeVisual _typeVisual(String type, ColorScheme colorScheme) {
  switch (type.toLowerCase()) {
    case 'putra':
      return _KosTypeVisual(
        icon: Icons.male,
        backgroundColor: Colors.blue.shade50,
        foregroundColor: Colors.blue.shade700,
      );
    case 'putri':
      return _KosTypeVisual(
        icon: Icons.female,
        backgroundColor: Colors.pink.shade50,
        foregroundColor: Colors.pink.shade700,
      );
    default:
      return _KosTypeVisual(
        icon: Icons.groups,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      );
  }
}
