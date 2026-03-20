import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trendify_ai_demo/features/result/providers/look_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/gender_toggle.dart';
import '../../../../core/widgets/screen_wrapper.dart';
import '../../../../core/widgets/trendify_header.dart';
import '../../../../core/widgets/trendify_text_field.dart';
import '../../../../core/widgets/upload_photo_card.dart';
import '../../providers/style_form_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _regionController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _occasionController;

  @override
  void initState() {
    super.initState();
    final form = ref.read(styleFormProvider);
    _regionController = TextEditingController(text: form.region);
    _heightController = TextEditingController(text: form.height);
    _weightController = TextEditingController(text: form.weight);
    _occasionController = TextEditingController(text: form.occasion);
  }

  @override
  void dispose() {
    _regionController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _occasionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Choose Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                _PickerOptionTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Camera',
                  subtitle: 'Take a fresh photo',
                  onTap: () async {
                    Navigator.pop(context);
                    final file =
                        await picker.pickImage(source: ImageSource.camera);
                    if (file != null) {
                      ref
                          .read(styleFormProvider.notifier)
                          .setImagePath(file.path);
                    }
                  },
                ),
                const SizedBox(height: 12),
                _PickerOptionTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Gallery',
                  subtitle: 'Browse from device',
                  onTap: () async {
                    Navigator.pop(context);
                    final file =
                        await picker.pickImage(source: ImageSource.gallery);
                    if (file != null) {
                      ref
                          .read(styleFormProvider.notifier)
                          .setImagePath(file.path);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _generateStyle() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(styleFormProvider.notifier);
    ref.read(lookProvider.notifier).clear();

    notifier.setRegion(_regionController.text.trim());
    notifier.setHeight(_heightController.text.trim());
    notifier.setWeight(_weightController.text.trim());
    notifier.setOccasion(_occasionController.text.trim());

    context.push('/loading');
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(styleFormProvider);

    return Scaffold(
      body: ScreenWrapper(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TrendifyHeader()
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: -0.15, end: 0),
                const SizedBox(height: 22),
                Text(
                  'Curate your perfect look.',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        height: 1.0,
                      ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms, duration: 350.ms)
                    .slideY(begin: 0.15, end: 0),
                const SizedBox(height: 10),
                const Text(
                  'Enter your style details and get a premium fashion recommendation with a rich demo experience.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 180.ms, duration: 350.ms)
                    .slideY(begin: 0.15, end: 0),
                const SizedBox(height: 26),
                _LuxuryPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SELECT GENDER',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GenderToggle(
                        value: form.gender,
                        onChanged: (value) {
                          ref.read(styleFormProvider.notifier).setGender(value);
                        },
                      ),
                      const SizedBox(height: 18),
                      TrendifyTextField(
                        label: 'Region / Country',
                        hintText: 'e.g. India, London, UAE',
                        controller: _regionController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter region / country';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TrendifyTextField(
                              label: 'Height',
                              hintText: 'e.g. 180 cm',
                              controller: _heightController,
                              keyboardType: TextInputType.text,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter height';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TrendifyTextField(
                              label: 'Weight',
                              hintText: 'e.g. 75 kg',
                              controller: _weightController,
                              keyboardType: TextInputType.text,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter weight';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TrendifyTextField(
                        label: 'Occasion',
                        hintText: 'e.g. Interview, Wedding, Party, Office',
                        controller: _occasionController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter occasion';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 260.ms, duration: 350.ms)
                    .slideY(begin: 0.12, end: 0),
                const SizedBox(height: 18),
                const Text(
                  'OPTIONAL: UPLOAD YOUR PHOTO',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 320.ms, duration: 350.ms),
                const SizedBox(height: 10),
                UploadPhotoCard(
                  imagePath: form.imagePath,
                  onTap: _pickImage,
                )
                    .animate()
                    .fadeIn(delay: 360.ms, duration: 350.ms)
                    .slideY(begin: 0.12, end: 0),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This demo generates rich dynamic fashion looks locally on your device, with no backend required.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 420.ms, duration: 350.ms)
                    .slideY(begin: 0.12, end: 0),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _generateStyle,
                    child: const Text('Generate Style'),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 350.ms)
                    .slideY(begin: 0.12, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LuxuryPanel extends StatelessWidget {
  final Widget child;

  const _LuxuryPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppColors.textPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
