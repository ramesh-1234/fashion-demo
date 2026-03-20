import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../home/providers/style_form_provider.dart';
import '../../../result/providers/look_provider.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  const LoadingScreen({super.key});

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;
  Timer? _tipTimer;
  int _tipIndex = 0;

  final List<String> _tips = const [
    'Analyzing your style inputs and occasion...',
    'Matching premium outfit combinations...',
    'Curating footwear, grooming, and accessories...',
    'Generating a polished fashion result...',
  ];

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _tipTimer = Timer.periodic(const Duration(milliseconds: 1600), (timer) {
      if (!mounted) return;
      setState(() {
        _tipIndex = (_tipIndex + 1) % _tips.length;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final form = ref.read(styleFormProvider);
      await ref.read(lookProvider.notifier).generateLook(form);

      if (!mounted) return;

      final result = ref.read(lookProvider);
      result.when(
        data: (look) {
          if (look != null) {
            context.go('/result');
          }
        },
        loading: () {},
        error: (_, __) {
          _showError();
        },
      );
    });
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Failed to generate style. Please try again.'),
      ),
    );
    context.go('/');
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lookState = ref.watch(lookProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: lookState.when(
              loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RotationTransition(
                    turns: _rotationController,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome,
                          size: 34,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .shimmer(duration: 1800.ms),
                  const SizedBox(height: 28),
                  Text(
                    'Curating your style...',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontSize: 38,
                          height: 1.0,
                        ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.18, end: 0),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.18),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      _tips[_tipIndex],
                      key: ValueKey(_tipIndex),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        _LoadingBar(delay: 0),
                        SizedBox(height: 12),
                        _LoadingBar(delay: 250),
                        SizedBox(height: 12),
                        _LoadingBar(delay: 450),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 150.ms, duration: 450.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 40),
                  const Text(
                    'POWERED BY TRENDIFY STYLISTS',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 2.2,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
                ],
              ),
              data: (_) => const SizedBox.shrink(),
              error: (_, __) => const Center(
                child: Text('Something went wrong'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingBar extends StatelessWidget {
  final int delay;

  const _LoadingBar({required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.lightChip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: 0.72,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(999),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .fadeIn(delay: delay.ms, duration: 600.ms)
              .then()
              .shimmer(duration: 1200.ms),
        ),
      ),
    );
  }
}
