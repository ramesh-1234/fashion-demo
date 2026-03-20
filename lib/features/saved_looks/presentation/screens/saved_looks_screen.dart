import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/look_model.dart';
import '../../../result/providers/look_provider.dart';

class SavedLooksScreen extends ConsumerWidget {
  const SavedLooksScreen({super.key});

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
            title: const Text('Delete saved look?'),
            content: Text(
              'Remove "${look.displayTitle}" from saved looks?',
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
      const SnackBar(content: Text('Saved look deleted')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedLooks = ref.watch(savedLooksProvider);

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
                      'Saved Looks',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 32,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: savedLooks.isEmpty
                  ? const _SavedLooksEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: savedLooks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final look = savedLooks[index];
                        return _SavedLookCard(
                          look: look,
                          onTap: () => _openLook(context, ref, look),
                          onDelete: () => _deleteLook(context, ref, look),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: 70 * index),
                              duration: 300.ms,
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

class _SavedLookCard extends StatelessWidget {
  final LookModel look;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SavedLookCard({
    required this.look,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        look.uploadedImagePath != null && look.uploadedImagePath!.isNotEmpty;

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
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: hasPhoto
                    ? Image.file(
                        File(look.uploadedImagePath!),
                        height: 110,
                        width: 92,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 110,
                        width: 92,
                        color: AppColors.lightChip,
                        alignment: Alignment.center,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MiniChip(label: look.country),
                          _MiniChip(label: look.gender.toUpperCase()),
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

class _SavedLooksEmptyState extends StatelessWidget {
  const _SavedLooksEmptyState();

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
                  Icons.bookmark_border_rounded,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No saved looks yet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 30,
                    ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Save your favorite generated looks and they will appear here.',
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
