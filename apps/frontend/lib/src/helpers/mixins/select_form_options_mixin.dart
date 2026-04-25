import 'package:flutter/material.dart';

mixin SelectFormOptionsMixin {
  void selectOptions<T>({
    required T option,
    required FormFieldState<List<T>> field,
    int? maxOptionsCount,
  }) {
    List<T> selectedValues = [...?field.value];
    final int index = selectedValues.indexOf(option);
    if (index != -1) {
      selectedValues.removeAt(index);
    } else {
      if (maxOptionsCount != null && selectedValues.length < maxOptionsCount) {
        selectedValues.add(option);
      } else if (maxOptionsCount == null) {
        selectedValues.add(option);
      }
    }
    field.didChange(selectedValues);
  }
}
