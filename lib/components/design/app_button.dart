import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonIcon { arrow, add, cancel, download, email, none }

/// The full-width button of the design system. A null [onPressed] shows the
/// inactive state.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonIcon icon;
  final bool isLoading;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon = AppButtonIcon.arrow,
    this.isLoading = false,
    this.height = 56,
  });

  static const _radius = BorderRadius.all(Radius.circular(20));
  static const _glowInset = 36.0;

  bool get _isPrimary => variant == AppButtonVariant.primary;
  bool get _hasIcon => icon != AppButtonIcon.none || isLoading;
  bool get _isInactive => onPressed == null && !isLoading;

  Color get _foreground {
    if (_isPrimary) return AppColors.white;
    return _isInactive ? AppColors.dustGrey : AppColors.purplePlum;
  }

  Color get _background {
    if (!_isPrimary) return AppColors.white;
    return _isInactive ? AppColors.dustGrey : AppColors.purplePlum;
  }

  Widget _buildIcon() {
    if (isLoading) {
      return SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: _foreground),
      );
    }
    return switch (icon) {
      AppButtonIcon.arrow => AppIcon('arrow_right', color: _foreground),
      AppButtonIcon.add => Icon(Icons.add_circle_outline, color: _foreground),
      AppButtonIcon.cancel => Icon(Icons.cancel_outlined, color: _foreground),
      AppButtonIcon.download => AppIcon('download_pdf', color: _foreground),
      AppButtonIcon.email => AppIcon('send_email', color: _foreground),
      AppButtonIcon.none => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final borderColor =
        _isInactive ? AppColors.lightGrey : AppColors.purplePlum;
    return Semantics(
      button: true,
      enabled: onPressed != null && !isLoading,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          if (_isPrimary && !_isInactive) const _Glow(inset: _glowInset),
          _buildButton(borderColor),
        ],
      ),
    );
  }

  Widget _buildButton(Color borderColor) => Material(
        color: _background,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: _isPrimary ? BorderSide.none : BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(
                horizontal: _hasIcon ? 20 : 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.buttontext1.copyWith(color: _foreground),
                  ),
                ),
                if (_hasIcon) const SizedBox(width: 4),
                _buildIcon(),
              ],
            ),
          ),
        ),
      );
}

/// The soft light under the lower edge of a primary button.
class _Glow extends StatelessWidget {
  final double inset;

  const _Glow({required this.inset});

  @override
  Widget build(BuildContext context) => Positioned(
        left: inset,
        right: inset,
        bottom: -4,
        height: 20,
        child: const DecoratedBox(
          decoration: BoxDecoration(boxShadow: [
            BoxShadow(color: AppColors.violet, blurRadius: 29),
          ]),
        ),
      );
}
