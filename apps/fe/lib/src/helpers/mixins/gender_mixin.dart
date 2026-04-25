import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/resources/resources.dart';

mixin GenderMixin {
  Gender parseGenderString(String? genderString) {
    return Gender.values.firstWhere((gender) => gender.value == genderString, orElse: () => Gender.other);
  }

  String getMannikinByGender(String gender) {
    return gender == Gender.male.value ? AppImages.mannikinMan : AppImages.mannikinWoman;
  }
}
