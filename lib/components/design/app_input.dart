import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// A labelled text field. A password can be shown and hidden.
class AppInput extends StatefulWidget {
  final String label;
  final String hint;
  final String icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's done button. Without it, the button moves on to
  /// the next field.
  final VoidCallback? onSubmitted;

  const AppInput({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  late bool _isHidden = widget.isPassword;

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color),
        borderRadius: BorderRadius.circular(14),
      );

  @override
  Widget build(BuildContext context) {
    final grey = TextStyles.withColor(textcolor: AppColors.darkGrey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: grey.bodytext3)),
        const SizedBox(height: 4),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            obscureText: _isHidden,
            autocorrect: !widget.isPassword,
            enableSuggestions: !widget.isPassword,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            textInputAction: widget.onSubmitted == null
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: (_) => widget.onSubmitted?.call(),
            style:
                TextStyles.withColor(textcolor: AppColors.deepBlue).bodytext2,
            cursorColor: AppColors.purplePlum,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: grey.bodytext2,
              filled: true,
              fillColor: AppColors.lilacPetals,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 13.5),
              // InputDecoration adds 4 px between the icon and the text.
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 4),
                child: AppIcon(widget.icon, size: 18),
              ),
              prefixIconConstraints: const BoxConstraints(),
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 48, maxHeight: 48),
              suffixIcon: widget.isPassword ? _buildToggle() : null,
              enabledBorder: _border(AppColors.lilacPetalsDark),
              focusedBorder: _border(AppColors.violet),
            ),
          ),
        ),
      ],
    );
  }

  // Out of the focus order: Next on the keyboard goes to the next field.
  Widget _buildToggle() => ExcludeFocus(
        child: IconButton(
          tooltip: _isHidden ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _isHidden = !_isHidden),
          icon:
              AppIcon(_isHidden ? 'hide_password' : 'show_password', size: 18),
        ),
      );
}
