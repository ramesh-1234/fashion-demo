import 'look_variant.dart';

class LookModel {
  final String id;
  final String country;
  final String gender;
  final String occasion;
  final List<LookVariant> variants;
  final String? uploadedImagePath;
  final DateTime createdAt;
  final bool isSaved;

  const LookModel({
    required this.id,
    required this.country,
    required this.gender,
    required this.occasion,
    required this.variants,
    required this.uploadedImagePath,
    required this.createdAt,
    required this.isSaved,
  });

  String get displayTitle {
    if (variants.isNotEmpty) return variants.first.title;
    return 'Untitled Look';
  }

  LookModel copyWith({
    bool? isSaved,
    String? country,
    String? gender,
    String? occasion,
    List<LookVariant>? variants,
    String? uploadedImagePath,
    DateTime? createdAt,
  }) {
    return LookModel(
      id: id,
      country: country ?? this.country,
      gender: gender ?? this.gender,
      occasion: occasion ?? this.occasion,
      variants: variants ?? this.variants,
      uploadedImagePath: uploadedImagePath ?? this.uploadedImagePath,
      createdAt: createdAt ?? this.createdAt,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'country': country,
      'gender': gender,
      'occasion': occasion,
      'variants': variants.map((e) => e.toMap()).toList(),
      'uploadedImagePath': uploadedImagePath,
      'createdAt': createdAt.toIso8601String(),
      'isSaved': isSaved,
    };
  }

  factory LookModel.fromMap(Map<dynamic, dynamic> map) {
    return LookModel(
      id: map['id'] as String,
      country: map['country'] as String,
      gender: map['gender'] as String,
      occasion: map['occasion'] as String,
      variants: (map['variants'] as List)
          .map((e) => LookVariant.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      uploadedImagePath: map['uploadedImagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isSaved: map['isSaved'] as bool? ?? false,
    );
  }
}
