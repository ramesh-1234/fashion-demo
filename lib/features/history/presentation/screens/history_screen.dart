import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/look_model.dart';
import '../../../result/providers/look_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _openLook(
    BuildContext context,
    WidgetRef ref,
    LookModel look,
  ) async {
    ref.read(lookProvider.notifier).setCurrentLook(look);
    context.push('/result');
  }

  Future<void> _deleteLook(
    BuildContext context,
    WidgetRef ref,
    LookModel look,
  ) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Text('Delete look from history?'),
            // content: Text(
            //   'Remove "${look.title}" from your history?',
            //   style: const TextStyle(height: 1.5),
            // ),

            content: Text(
              'Remove "${look.displayTitle.isNotEmpty ? look.displayTitle : 'this look'}" from your history looks?',
              style: const TextStyle(height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    await ref.read(lookProvider.notifier).deleteLook(look.id);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Look removed from history')),
    );
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final historyLooks = ref.read(historyLooksProvider);
    if (historyLooks.isEmpty) return;

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Text('Clear history?'),
            content: const Text(
              'This will remove all generated looks from your local history.',
              style: TextStyle(height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Clear All'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    await ref.read(lookProvider.notifier).clearHistory();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('History cleared')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyLooks = ref.watch(historyLooksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'History',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 32,
                          ),
                    ),
                  ),
                  if (historyLooks.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _clearHistory(context, ref),
                      icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                      label: const Text('Clear All'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: historyLooks.isEmpty
                  ? const _HistoryEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: historyLooks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final look = historyLooks[index];
                        return _HistoryLookCard(
                          look: look,
                          onTap: () => _openLook(context, ref, look),
                          onDelete: () => _deleteLook(context, ref, look),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: 60 * index),
                              duration: 280.ms,
                            )
                            .slideY(begin: 0.08, end: 0);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryLookCard extends StatelessWidget {
  final LookModel look;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryLookCard({
    required this.look,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('dd MMM yyyy • hh:mm a').format(look.createdAt);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.035),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: (look.uploadedImagePath != null &&
                            look.uploadedImagePath!.isNotEmpty)
                        ? Image.file(
                            File(look.uploadedImagePath!),
                            height: 118,
                            width: 96,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 118,
                            width: 96,
                            color: AppColors.lightChip,
                            alignment: Alignment.center,
                            child:
                                const Icon(Icons.image_not_supported_outlined),
                          ),
                  ),
                  if (look.isSaved)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.72),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bookmark,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        look.variants.isNotEmpty
                            ? look.variants.first.title
                            : 'Untitled Look',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 26,
                              height: 1.0,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MiniChip(label: look.country),
                          _MiniChip(label: look.gender.toUpperCase()),
                          if (look.isSaved) const _MiniChip(label: 'SAVED'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        look.occasion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.more_vert),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;

  const _MiniChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.lightChip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _HistoryEmptyState extends StatelessWidget {
  const _HistoryEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.lightChip,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No history yet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 30,
                    ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Every generated look will appear here so you can revisit it anytime.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Generate a Look'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
