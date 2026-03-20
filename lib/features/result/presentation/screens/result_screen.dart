import 'dart:io';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/look_model.dart';
import '../../../../models/look_variant.dart';
import '../../../home/providers/style_form_provider.dart';
import '../../providers/look_provider.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  int selectedVariantIndex = 0;

  void _startOver() {
    ref.read(styleFormProvider.notifier).reset();
    ref.read(lookProvider.notifier).clear();
    context.go('/');
  }

  void _newStyle() {
    setState(() {
      selectedVariantIndex = 0;
    });
    context.push('/loading');
  }

  Future<void> _saveLook(LookModel look) async {
    final alreadySaved = look.isSaved;
    await ref.read(lookProvider.notifier).saveCurrentLook();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadySaved ? 'Look already saved' : 'Look saved successfully',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lookState = ref.watch(lookProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: lookState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _ResultErrorState(onBack: _startOver),
          data: (look) {
            if (look == null || look.variants.isEmpty) {
              return _EmptyResultState(onBack: _startOver);
            }

            if (selectedVariantIndex >= look.variants.length) {
              selectedVariantIndex = 0;
            }

            final selectedVariant = look.variants[selectedVariantIndex];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.auto_awesome, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'TRENDIFY AI',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _startOver,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Start Over'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _HeroLookCard(
                        look: look,
                        selectedVariant: selectedVariant,
                        selectedIndex: selectedVariantIndex,
                        onVariantSelected: (index) {
                          setState(() {
                            selectedVariantIndex = index;
                          });
                        },
                      )
                          .animate()
                          .fadeIn(duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      const SizedBox(height: 16),
                      if (look.uploadedImagePath != null &&
                          look.uploadedImagePath!.isNotEmpty)
                        _InputPhotoCard(imagePath: look.uploadedImagePath!)
                            .animate()
                            .fadeIn(delay: 60.ms, duration: 300.ms)
                            .slideY(begin: 0.06, end: 0),
                      if (look.uploadedImagePath != null &&
                          look.uploadedImagePath!.isNotEmpty)
                        const SizedBox(height: 16),
                      _ResultSectionCard(
                        title: 'Style Recommendation',
                        body: selectedVariant.styleRecommendation,
                        icon: Icons.auto_awesome,
                      )
                          .animate()
                          .fadeIn(delay: 80.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      _ResultSectionCard(
                        title: 'Outfit',
                        body: selectedVariant.outfit,
                        icon: Icons.checkroom_outlined,
                      )
                          .animate()
                          .fadeIn(delay: 140.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      _ResultSectionCard(
                        title: 'Grooming',
                        body: selectedVariant.grooming,
                        icon: Icons.face_retouching_natural,
                      )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      _ResultSectionCard(
                        title: 'Eyewear',
                        body: selectedVariant.eyewear,
                        icon: Icons.visibility_outlined,
                      )
                          .animate()
                          .fadeIn(delay: 260.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      _ResultSectionCard(
                        title: 'Footwear',
                        body: selectedVariant.footwear,
                        icon: Icons.hiking_outlined,
                      )
                          .animate()
                          .fadeIn(delay: 320.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      _ResultSectionCard(
                        title: 'Accessories',
                        body: selectedVariant.accessories,
                        icon: Icons.watch_outlined,
                      )
                          .animate()
                          .fadeIn(delay: 380.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _newStyle,
                              icon: const Icon(Icons.auto_awesome_outlined),
                              label: const Text('New Style'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _saveLook(look),
                              icon: Icon(
                                look.isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                              ),
                              label: Text(look.isSaved ? 'Saved' : 'Save Look'),
                            ),
                          ),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: 440.ms, duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroLookCard extends StatelessWidget {
  final LookModel look;
  final LookVariant selectedVariant;
  final int selectedIndex;
  final ValueChanged<int> onVariantSelected;

  const _HeroLookCard({
    required this.look,
    required this.selectedVariant,
    required this.selectedIndex,
    required this.onVariantSelected,
  });

  @override
  Widget build(BuildContext context) {
    final hasUploadedPhoto =
        look.uploadedImagePath != null && look.uploadedImagePath!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 340,
              width: double.infinity,
              child: hasUploadedPhoto
                  ? _StyledImagePreview(
                      imagePath: look.uploadedImagePath!,
                      styleKey: selectedVariant.styleKey,
                      isHero: true,
                    )
                  : _NoImageFallback(styleKey: selectedVariant.styleKey),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedVariant.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 32,
                            height: 1.0,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.lightChip,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        look.country,
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      look.occasion,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  look.gender.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CarouselSlider.builder(
            itemCount: look.variants.length,
            options: CarouselOptions(
              height: 78,
              viewportFraction: 0.24,
              enableInfiniteScroll: false,
              padEnds: false,
            ),
            itemBuilder: (context, index, realIndex) {
              final variant = look.variants[index];
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () => onVariantSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? Colors.black : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: hasUploadedPhoto
                        ? _StyledImagePreview(
                            imagePath: look.uploadedImagePath!,
                            styleKey: variant.styleKey,
                            isHero: false,
                          )
                        : _NoImageFallback(styleKey: variant.styleKey),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StyledImagePreview extends StatelessWidget {
  final String imagePath;
  final String styleKey;
  final bool isHero;

  const _StyledImagePreview({
    required this.imagePath,
    required this.styleKey,
    required this.isHero,
  });

  @override
  Widget build(BuildContext context) {
    final config = _styleConfig(styleKey);

    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.scale(
          scale: config.scale,
          child: Transform.translate(
            offset: config.offset,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                config.tint.withOpacity(config.tintOpacity),
                config.blendMode,
              ),
              child: Image.file(
                File(imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                config.gradientStart.withOpacity(config.gradientOpacity),
                config.gradientEnd.withOpacity(config.gradientOpacity),
              ],
            ),
          ),
        ),
        if (config.showTopGlow)
          Positioned(
            top: isHero ? 18 : 6,
            left: isHero ? 18 : 6,
            child: Container(
              width: isHero ? 90 : 28,
              height: isHero ? 90 : 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
        Positioned(
          top: isHero ? 14 : 6,
          right: isHero ? 14 : 6,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isHero ? 12 : 6,
              vertical: isHero ? 8 : 4,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.70),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              isHero ? _styleLabel(styleKey) : '',
              style: TextStyle(
                color: Colors.white,
                fontSize: isHero ? 11 : 0,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (isHero)
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.18)),
              ),
              child: const Text(
                'AI Style Preview',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
      ],
    );
  }

  _StyleVisualConfig _styleConfig(String key) {
    switch (key) {
      case 'clean_formal':
        return const _StyleVisualConfig(
          tint: Color(0xFF244B66),
          tintOpacity: 0.16,
          blendMode: BlendMode.overlay,
          gradientStart: Color(0xFF0F2027),
          gradientEnd: Color(0xFF2C5364),
          gradientOpacity: 0.12,
          scale: 1.02,
          offset: Offset(0, 0),
          showTopGlow: false,
        );
      case 'executive_edge':
        return const _StyleVisualConfig(
          tint: Color(0xFF1D3557),
          tintOpacity: 0.22,
          blendMode: BlendMode.multiply,
          gradientStart: Color(0xFF141E30),
          gradientEnd: Color(0xFF243B55),
          gradientOpacity: 0.16,
          scale: 1.06,
          offset: Offset(0, -4),
          showTopGlow: true,
        );
      case 'minimal_luxe':
        return const _StyleVisualConfig(
          tint: Color(0xFFD4B483),
          tintOpacity: 0.14,
          blendMode: BlendMode.softLight,
          gradientStart: Color(0xFF614385),
          gradientEnd: Color(0xFF516395),
          gradientOpacity: 0.08,
          scale: 1.03,
          offset: Offset(0, 0),
          showTopGlow: true,
        );
      case 'studio_neutral':
        return const _StyleVisualConfig(
          tint: Color(0xFF8D99AE),
          tintOpacity: 0.10,
          blendMode: BlendMode.overlay,
          gradientStart: Color(0xFF232526),
          gradientEnd: Color(0xFF414345),
          gradientOpacity: 0.08,
          scale: 1.00,
          offset: Offset(0, 0),
          showTopGlow: false,
        );
      case 'warm_festive':
        return const _StyleVisualConfig(
          tint: Color(0xFFE76F51),
          tintOpacity: 0.18,
          blendMode: BlendMode.softLight,
          gradientStart: Color(0xFFFFB347),
          gradientEnd: Color(0xFFFFCC33),
          gradientOpacity: 0.12,
          scale: 1.04,
          offset: Offset(0, -2),
          showTopGlow: true,
        );
      case 'golden_evening':
        return const _StyleVisualConfig(
          tint: Color(0xFFD4AF37),
          tintOpacity: 0.18,
          blendMode: BlendMode.overlay,
          gradientStart: Color(0xFF42275A),
          gradientEnd: Color(0xFF734B6D),
          gradientOpacity: 0.16,
          scale: 1.05,
          offset: Offset(0, -3),
          showTopGlow: true,
        );
      case 'regal_soft':
        return const _StyleVisualConfig(
          tint: Color(0xFF9D4EDD),
          tintOpacity: 0.14,
          blendMode: BlendMode.softLight,
          gradientStart: Color(0xFF5F0A87),
          gradientEnd: Color(0xFFA4508B),
          gradientOpacity: 0.10,
          scale: 1.03,
          offset: Offset(0, 0),
          showTopGlow: true,
        );
      case 'soft_glam':
        return const _StyleVisualConfig(
          tint: Color(0xFFF4A261),
          tintOpacity: 0.14,
          blendMode: BlendMode.screen,
          gradientStart: Color(0xFFEDC9AF),
          gradientEnd: Color(0xFFF6E7D8),
          gradientOpacity: 0.10,
          scale: 1.02,
          offset: Offset(0, 0),
          showTopGlow: true,
        );
      case 'night_edge':
        return const _StyleVisualConfig(
          tint: Color(0xFF111827),
          tintOpacity: 0.22,
          blendMode: BlendMode.multiply,
          gradientStart: Color(0xFF0F0C29),
          gradientEnd: Color(0xFF302B63),
          gradientOpacity: 0.16,
          scale: 1.08,
          offset: Offset(0, -6),
          showTopGlow: true,
        );
      case 'cool_contrast':
        return const _StyleVisualConfig(
          tint: Color(0xFF457B9D),
          tintOpacity: 0.18,
          blendMode: BlendMode.overlay,
          gradientStart: Color(0xFF1D4350),
          gradientEnd: Color(0xFFA43931),
          gradientOpacity: 0.12,
          scale: 1.05,
          offset: Offset(0, -2),
          showTopGlow: false,
        );
      case 'urban_flash':
        return const _StyleVisualConfig(
          tint: Color(0xFFEF476F),
          tintOpacity: 0.16,
          blendMode: BlendMode.softLight,
          gradientStart: Color(0xFF3A1C71),
          gradientEnd: Color(0xFFD76D77),
          gradientOpacity: 0.14,
          scale: 1.06,
          offset: Offset(0, -4),
          showTopGlow: true,
        );
      case 'soft_night':
        return const _StyleVisualConfig(
          tint: Color(0xFF2B2D42),
          tintOpacity: 0.14,
          blendMode: BlendMode.multiply,
          gradientStart: Color(0xFF232526),
          gradientEnd: Color(0xFF414345),
          gradientOpacity: 0.12,
          scale: 1.03,
          offset: Offset(0, 0),
          showTopGlow: false,
        );
      default:
        return const _StyleVisualConfig(
          tint: Color(0xFF3A506B),
          tintOpacity: 0.12,
          blendMode: BlendMode.overlay,
          gradientStart: Color(0xFF1F4037),
          gradientEnd: Color(0xFF99F2C8),
          gradientOpacity: 0.08,
          scale: 1.02,
          offset: Offset(0, 0),
          showTopGlow: false,
        );
    }
  }

  String _styleLabel(String key) {
    switch (key) {
      case 'clean_formal':
        return 'Formal';
      case 'executive_edge':
        return 'Executive';
      case 'minimal_luxe':
        return 'Minimal Luxe';
      case 'studio_neutral':
        return 'Professional';
      case 'warm_festive':
        return 'Festive';
      case 'golden_evening':
        return 'Luxury';
      case 'regal_soft':
        return 'Regal';
      case 'soft_glam':
        return 'Soft Glam';
      case 'night_edge':
        return 'Night Edge';
      case 'cool_contrast':
        return 'Cool Contrast';
      case 'urban_flash':
        return 'Bold';
      case 'soft_night':
        return 'After Hours';
      default:
        return 'Styled';
    }
  }
}

class _StyleVisualConfig {
  final Color tint;
  final double tintOpacity;
  final BlendMode blendMode;
  final Color gradientStart;
  final Color gradientEnd;
  final double gradientOpacity;
  final double scale;
  final Offset offset;
  final bool showTopGlow;

  const _StyleVisualConfig({
    required this.tint,
    required this.tintOpacity,
    required this.blendMode,
    required this.gradientStart,
    required this.gradientEnd,
    required this.gradientOpacity,
    required this.scale,
    required this.offset,
    required this.showTopGlow,
  });
}

class _NoImageFallback extends StatelessWidget {
  final String styleKey;

  const _NoImageFallback({required this.styleKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.lightChip,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, size: 40),
          const SizedBox(height: 12),
          Text(
            'Upload photo for styled preview',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _InputPhotoCard extends StatelessWidget {
  final String imagePath;

  const _InputPhotoCard({
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.file(
              File(imagePath),
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Input Photo',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'This uploaded image is used as the style reference for the demo flow.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultSectionCard extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;

  const _ResultSectionCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.lightChip,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textPrimary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResultState extends StatelessWidget {
  final VoidCallback onBack;

  const _EmptyResultState({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_outlined, size: 40),
              const SizedBox(height: 14),
              Text(
                'No style generated yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              const Text(
                'Go back and generate your first premium look.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onBack,
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultErrorState extends StatelessWidget {
  final VoidCallback onBack;

  const _ResultErrorState({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 14),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              const Text(
                'Please go back and try generating the style again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onBack,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
