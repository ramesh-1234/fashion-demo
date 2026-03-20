import 'package:uuid/uuid.dart';
import '../models/look_model.dart';
import '../models/look_variant.dart';
import '../models/style_form_model.dart';

class FakeAiStylistService {
  final Uuid _uuid = const Uuid();

  Future<LookModel> generateLook(StyleFormModel form) async {
    await Future.delayed(const Duration(seconds: 3));

    final occasionType = _occasionType(form.occasion);

    return LookModel(
      id: _uuid.v4(),
      country:
          form.region.trim().isEmpty ? 'GLOBAL' : form.region.toUpperCase(),
      gender: form.gender,
      occasion: form.occasion,
      variants: _buildVariants(form, occasionType),
      uploadedImagePath: form.imagePath,
      createdAt: DateTime.now(),
      isSaved: false,
    );
  }

  String _occasionType(String occasion) {
    final text = occasion.toLowerCase();
    if (text.contains('interview')) return 'interview';
    if (text.contains('wedding')) return 'wedding';
    if (text.contains('party')) return 'party';
    if (text.contains('office')) return 'office';
    if (text.contains('casual')) return 'casual';
    if (text.contains('date')) return 'date';
    return 'general';
  }

  List<LookVariant> _buildVariants(StyleFormModel form, String occasionType) {
    switch (occasionType) {
      case 'interview':
        return [
          const LookVariant(
            styleKey: 'clean_formal',
            title: 'The Interview Look',
            styleRecommendation:
                'A clean, sharp, and structured formal presentation designed to create a confident first impression.',
            outfit:
                'Top: Crisp premium formal shirt\nBottom: Tailored trousers\nOuter: Sharp blazer\nFit: Clean professional silhouette',
            grooming:
                'Hair: Neat, controlled styling\nFinish: Fresh and professional grooming',
            eyewear:
                'Minimal rectangular or semi-rimless frames for a polished formal presence.',
            footwear:
                'Classic leather Oxfords or polished loafers in dark tones.',
            accessories:
                'Classic watch, formal belt, and a subtle executive finish.',
          ),
          const LookVariant(
            styleKey: 'executive_edge',
            title: 'The Executive Fit',
            styleRecommendation:
                'A slightly stronger, more authoritative look with premium workwear styling.',
            outfit:
                'Top: Textured formal shirt\nBottom: Structured pants\nOuter: Tailored executive blazer\nFit: Premium boardroom silhouette',
            grooming:
                'Hair: Side-controlled styling\nFinish: Sharp and senior-professional appearance',
            eyewear: 'Gunmetal frames with a premium corporate feel.',
            footwear: 'Refined lace-ups or luxury formal loafers.',
            accessories:
                'Minimal premium watch, smart belt, and sleek office-ready accents.',
          ),
          const LookVariant(
            styleKey: 'minimal_luxe',
            title: 'The Sharp Formal',
            styleRecommendation:
                'A minimal luxury interpretation of formal wear with a softer, premium finish.',
            outfit:
                'Top: Premium solid shirt\nBottom: Tapered trousers\nOuter: Lightweight refined blazer\nFit: Streamlined formal silhouette',
            grooming:
                'Hair: Smart trimmed styling\nFinish: Clean and understated premium grooming',
            eyewear: 'Light square frames with a minimal executive aesthetic.',
            footwear: 'Luxury minimalist formal shoes with a clean silhouette.',
            accessories:
                'Subtle watch and clean essentials with a refined luxury tone.',
          ),
          const LookVariant(
            styleKey: 'studio_neutral',
            title: 'The Minimal Professional',
            styleRecommendation:
                'A refined, distraction-free professional look that feels calm, capable, and polished.',
            outfit:
                'Top: Smart luxury shirt\nBottom: Clean-cut trousers\nOuter: Minimal no-fuss blazer\nFit: Quietly confident professional shape',
            grooming:
                'Hair: Minimal professional finish\nFinish: Understated polished appearance',
            eyewear:
                'Simple structured frames that support a composed formal look.',
            footwear: 'Dark clean formal shoes with timeless styling.',
            accessories: 'Elegant essentials with a clean, restrained finish.',
          ),
        ];

      case 'wedding':
        return [
          const LookVariant(
            styleKey: 'warm_festive',
            title: 'The Wedding Edit',
            styleRecommendation:
                'A richer, festive visual mood designed for a special-event look.',
            outfit:
                'Top: Luxe festive styling\nBottom: Occasion-ready tailored base\nOuter: Elevated celebration layer\nFit: Graceful premium silhouette',
            grooming:
                'Hair: Polished celebratory styling\nFinish: Elegant event-ready grooming',
            eyewear: 'Refined frames with subtle premium detailing.',
            footwear: 'Elegant occasion footwear with a polished finish.',
            accessories:
                'Festive watch, premium accents, and elegant finishing touches.',
          ),
          const LookVariant(
            styleKey: 'golden_evening',
            title: 'The Luxe Celebration',
            styleRecommendation:
                'A wedding-ready luxury look with warmer tones and a richer finish.',
            outfit:
                'Top: Occasion-specific premium styling\nBottom: Tailored eventwear base\nOuter: Luxe elevated layer\nFit: Rich celebration silhouette',
            grooming:
                'Hair: Defined polished styling\nFinish: Premium celebration grooming',
            eyewear: 'Stylish premium frames with soft statement character.',
            footwear: 'Polished event shoes or elegant formal footwear.',
            accessories:
                'Luxury watch, refined statement accents, and a complete occasion finish.',
          ),
          const LookVariant(
            styleKey: 'regal_soft',
            title: 'The Regal Occasion',
            styleRecommendation:
                'A softer regal styling direction with graceful and premium visual balance.',
            outfit:
                'Top: Premium occasion layer\nBottom: Refined structured base\nOuter: Soft luxe finish\nFit: Elegant occasion silhouette',
            grooming:
                'Hair: Controlled soft styling\nFinish: Sophisticated event grooming',
            eyewear: 'Light premium frames for an elevated formal presence.',
            footwear:
                'Elegant polished footwear with occasion-friendly detail.',
            accessories: 'Refined jewelry/watch and graceful occasion accents.',
          ),
          const LookVariant(
            styleKey: 'soft_glam',
            title: 'The Elegant Festive',
            styleRecommendation:
                'A polished festive direction that looks premium without becoming too heavy.',
            outfit:
                'Top: Festive polished styling\nBottom: Smart occasion-ready silhouette\nOuter: Optional refined event layer\nFit: Balanced premium shape',
            grooming:
                'Hair: Soft polished styling\nFinish: Camera-ready festive grooming',
            eyewear: 'Elegant minimal premium frames.',
            footwear: 'Dress footwear with a graceful elevated look.',
            accessories:
                'Soft luxury accessories with a refined celebratory finish.',
          ),
        ];

      case 'party':
        return [
          const LookVariant(
            styleKey: 'night_edge',
            title: 'The Evening Statement',
            styleRecommendation:
                'A bolder, sharper style direction with an evening-ready visual impact.',
            outfit:
                'Top: Statement evening styling\nBottom: Sleek tailored base\nOuter: Optional sharp layer\nFit: Strong modern silhouette',
            grooming:
                'Hair: Textured stylish finish\nFinish: Camera-ready evening grooming',
            eyewear: 'Statement-friendly slim frames with modern attitude.',
            footwear: 'Sharp evening shoes or sleek premium footwear.',
            accessories: 'Statement watch and refined night-out accents.',
          ),
          const LookVariant(
            styleKey: 'cool_contrast',
            title: 'The Night Out Look',
            styleRecommendation:
                'A cooler, contrast-rich look suited for stylish nightlife energy.',
            outfit:
                'Top: Dark premium layer\nBottom: Tapered sleek base\nOuter: Sharp lightweight jacket\nFit: Confident after-hours silhouette',
            grooming:
                'Hair: Modern textured styling\nFinish: Fresh and stylish evening presence',
            eyewear: 'Dark minimal frames with a strong urban mood.',
            footwear: 'Modern evening loafers or luxury sharp casual shoes.',
            accessories:
                'Minimal statement accessories with a clean bold finish.',
          ),
          const LookVariant(
            styleKey: 'urban_flash',
            title: 'The Bold Edit',
            styleRecommendation:
                'A fashion-forward variant with higher visual presence and sharper styling energy.',
            outfit:
                'Top: Bold premium styling\nBottom: Sleek lower silhouette\nOuter: Elevated fashion layer\nFit: Strong statement look',
            grooming:
                'Hair: Defined modern texture\nFinish: Bold polished styling',
            eyewear: 'Slim edgy frames that complement sharper looks.',
            footwear: 'Statement footwear with premium contrast.',
            accessories: 'Fashion-driven accents with a confident finish.',
          ),
          const LookVariant(
            styleKey: 'soft_night',
            title: 'The After-Hours Style',
            styleRecommendation:
                'A smoother, upscale night styling direction that stays rich without looking loud.',
            outfit:
                'Top: Refined evening layer\nBottom: Clean tapered structure\nOuter: Optional soft luxe finish\nFit: Balanced upscale silhouette',
            grooming:
                'Hair: Soft polished style\nFinish: Premium understated night grooming',
            eyewear: 'Minimal luxury frames with subtle character.',
            footwear: 'Elegant evening footwear with clean premium lines.',
            accessories: 'Refined watch and subtle night-ready luxury details.',
          ),
        ];

      default:
        return [
          const LookVariant(
            styleKey: 'clean_formal',
            title: 'The Signature Look',
            styleRecommendation:
                'A premium, balanced, and trend-aware styling direction for a strong demo presentation.',
            outfit:
                'Top: Premium smartwear styling\nBottom: Tailored base\nOuter: Elevated layer\nFit: Clean premium silhouette',
            grooming:
                'Hair: Neat polished styling\nFinish: Fresh premium grooming',
            eyewear: 'Minimal premium frames with clean structure.',
            footwear: 'Refined footwear with a polished premium finish.',
            accessories: 'Classic accessories with a clean luxury feel.',
          ),
          const LookVariant(
            styleKey: 'minimal_luxe',
            title: 'The Premium Edit',
            styleRecommendation:
                'A softer luxury direction with modern polished styling.',
            outfit:
                'Top: Smart premium top layer\nBottom: Tailored modern base\nOuter: Minimal luxe finish\nFit: Refined silhouette',
            grooming:
                'Hair: Soft premium control\nFinish: Elegant understated grooming',
            eyewear: 'Light premium frames for a modern polished look.',
            footwear: 'Luxury minimalist footwear with subtle elegance.',
            accessories: 'Minimal accessories with premium detailing.',
          ),
          const LookVariant(
            styleKey: 'studio_neutral',
            title: 'The Modern Classic',
            styleRecommendation:
                'A timeless modern look with clean styling and broad appeal.',
            outfit:
                'Top: Modern classic styling\nBottom: Clean tailored structure\nOuter: Optional premium layer\nFit: Timeless balanced shape',
            grooming:
                'Hair: Classic neat styling\nFinish: Clean modern grooming',
            eyewear: 'Classic structured frames for a timeless effect.',
            footwear: 'Classic premium footwear with a neat finish.',
            accessories: 'Understated classic accessories with modern polish.',
          ),
          const LookVariant(
            styleKey: 'executive_edge',
            title: 'The Curated Style',
            styleRecommendation:
                'A tailored premium option designed to feel finished and elevated.',
            outfit:
                'Top: Curated smartwear styling\nBottom: Structured premium base\nOuter: Refined tailored finish\nFit: Elevated polished silhouette',
            grooming:
                'Hair: Controlled polished texture\nFinish: Elevated well-groomed appearance',
            eyewear: 'Structured premium frames with refined presence.',
            footwear: 'Elevated premium footwear with smart detailing.',
            accessories:
                'Curated essentials that complete the premium styling story.',
          ),
        ];
    }
  }
}
