import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

final class GridSelectorWidget<T> extends StatefulWidget {
  const GridSelectorWidget({
    super.key,
    required this.formKey,
    required this.fieldBuilder,
    this.initialValue,
    this.validator,
    this.isScrollable = false,
    this.label,
    this.childAspectRatio = 2.7,
  });

  final String formKey;
  final T? initialValue;
  final List<Widget> Function(FormFieldState<T> field) fieldBuilder;
  final FormFieldValidator<T>? validator;
  final bool isScrollable;
  final Widget? label;
  final double childAspectRatio;

  @override
  State<GridSelectorWidget<T>> createState() => _GridSelectorWidgetState<T>();
}

final class _GridSelectorWidgetState<T> extends State<GridSelectorWidget<T>> {
  @override
  Widget build(BuildContext context) {
    return FormBuilderField<T>(
      name: widget.formKey,
      initialValue: widget.initialValue,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final optionWidgets = widget.fieldBuilder(field);
        final Widget gridView = GridView.count(
          scrollDirection: Axis.vertical,
          crossAxisCount: 2,
          primary: false,
          shrinkWrap: true,
          childAspectRatio: widget.childAspectRatio,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: optionWidgets,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            widget.label != null ? widget.label! : const SizedBox.shrink(),
            widget.isScrollable ? Expanded(child: gridView) : gridView,
          ],
        );
      },
      validator: widget.validator,
    );
  }
}
