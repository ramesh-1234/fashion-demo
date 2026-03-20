class StyleFormModel {
  final String gender;
  final String region;
  final String height;
  final String weight;
  final String occasion;
  final String? imagePath;

  const StyleFormModel({
    required this.gender,
    required this.region,
    required this.height,
    required this.weight,
    required this.occasion,
    this.imagePath,
  });

  factory StyleFormModel.initial() {
    return const StyleFormModel(
      gender: 'male',
      region: '',
      height: '',
      weight: '',
      occasion: '',
      imagePath: null,
    );
  }

  StyleFormModel copyWith({
    String? gender,
    String? region,
    String? height,
    String? weight,
    String? occasion,
    String? imagePath,
  }) {
    return StyleFormModel(
      gender: gender ?? this.gender,
      region: region ?? this.region,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      occasion: occasion ?? this.occasion,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
