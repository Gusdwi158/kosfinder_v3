import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/utils/formatters.dart';
import '../models/kos.dart';

/// Halaman detail informasi kos untuk pencari kos.
class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({
    super.key,
    required this.kos,
    this.launchExternalUrl,
  });

  final Kos kos;

  /// Callback opsional untuk membuka tautan eksternal (berguna saat pengujian).
  final Future<bool> Function(Uri uri)? launchExternalUrl;

  Future<void> _copyWhatsappNumber(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: kos.ownerWhatsapp));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp disalin')),
      );
  }

  Future<void> _openWhatsapp(BuildContext context) async {
    final normalized = normalizeWhatsappNumber(kos.ownerWhatsapp);
    if (normalized.isEmpty) {
      _showWhatsappError(context);
      return;
    }

    final uri = buildWhatsappUri(kos.ownerWhatsapp);
    final launcher =
        launchExternalUrl ??
        (Uri target) => launchUrl(target, mode: LaunchMode.externalApplication);

    try {
      final launched = await launcher(uri);
      if (!launched && context.mounted) {
        _showWhatsappError(context);
      }
    } catch (_) {
      if (context.mounted) {
        _showWhatsappError(context);
      }
    }
  }

  void _showWhatsappError(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal membuka WhatsApp. Pastikan WhatsApp terpasang di perangkat Anda.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    kos.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (kos.isFull) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade700,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Penuh',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    _typeIcon(kos.type),
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  label: Text('Kos ${kos.type}'),
                ),
                Chip(
                  avatar: Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  label: Text(kos.area),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatRupiahPerMonth(kos.pricePerMonth),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.meeting_room_outlined,
                          size: 20,
                          color: kos.isFull
                              ? Colors.red.shade700
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${kos.availableRooms} dari ${kos.totalRooms} kamar tersedia',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: kos.isFull
                                ? Colors.red.shade700
                                : colorScheme.onSurface,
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
            ),
            const SizedBox(height: 20),
            Text(
              'Alamat Lengkap',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              kos.address,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Text(
              'Fasilitas',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (kos.facilities.isEmpty)
              Text(
                'Belum ada data fasilitas.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kos.facilities
                    .map((facility) => Chip(label: Text(facility)))
                    .toList(),
              ),
            if (kos.description.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Deskripsi',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                kos.description,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Kontak Pemilik',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            kos.ownerName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            kos.ownerWhatsapp,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _copyWhatsappNumber(context),
                            icon: const Icon(Icons.copy_outlined),
                            label: const Text('Salin Nomor'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openWhatsapp(context),
                            icon: const Icon(Icons.chat_outlined),
                            label: const Text('Hubungi via WhatsApp'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _typeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'putra':
      return Icons.male;
    case 'putri':
      return Icons.female;
    default:
      return Icons.groups;
  }
}
