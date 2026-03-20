class LookVariant {
  final String styleKey;
  final String title;
  final String styleRecommendation;
  final String outfit;
  final String grooming;
  final String eyewear;
  final String footwear;
  final String accessories;

  const LookVariant({
    required this.styleKey,
    required this.title,
    required this.styleRecommendation,
    required this.outfit,
    required this.grooming,
    required this.eyewear,
    required this.footwear,
    required this.accessories,
  });

  Map<String, dynamic> toMap() {
    return {
      'styleKey': styleKey,
      'title': title,
      'styleRecommendation': styleRecommendation,
      'outfit': outfit,
      'grooming': grooming,
      'eyewear': eyewear,
      'footwear': footwear,
      'accessories': accessories,
    };
  }

  factory LookVariant.fromMap(Map<dynamic, dynamic> map) {
    return LookVariant(
      styleKey: map['styleKey'] as String,
      title: map['title'] as String,
      styleRecommendation: map['styleRecommendation'] as String,
      outfit: map['outfit'] as String,
      grooming: map['grooming'] as String,
      eyewear: map['eyewear'] as String,
      footwear: map['footwear'] as String,
      accessories: map['accessories'] as String,
    );
  }
}
