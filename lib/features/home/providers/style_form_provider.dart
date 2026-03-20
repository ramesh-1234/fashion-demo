import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/style_form_model.dart';

class StyleFormNotifier extends StateNotifier<StyleFormModel> {
  StyleFormNotifier() : super(StyleFormModel.initial());

  void setGender(String value) => state = state.copyWith(gender: value);
  void setRegion(String value) => state = state.copyWith(region: value);
  void setHeight(String value) => state = state.copyWith(height: value);
  void setWeight(String value) => state = state.copyWith(weight: value);
  void setOccasion(String value) => state = state.copyWith(occasion: value);
  void setImagePath(String? value) => state = state.copyWith(imagePath: value);
  void reset() => state = StyleFormModel.initial();
}

final styleFormProvider =
    StateNotifierProvider<StyleFormNotifier, StyleFormModel>(
  (ref) => StyleFormNotifier(),
);
