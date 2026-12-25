import 'package:anymex/controllers/settings/methods.dart';
import 'package:anymex/controllers/settings/settings.dart';
import 'package:anymex/utils/liquid_glass_config.dart';
import 'package:flutter/material.dart';
import 'package:anymex/utils/theme_extensions.dart';
import 'package:get/get.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_border.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class AnymeXChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Function(bool e) onSelected;
  final bool showCheck;
  final Widget? avatar;

  const AnymeXChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.showCheck = true,
    this.avatar,
  });

  BoxShadow glowingShadow(BuildContext context) {
    final controller = Get.find<Settings>();
    if (controller.glowMultiplier == 0.0) {
      return BoxShadow(
          color: context.colors.surface.opaque(0, iReallyMeanIt: true));
    } else {
      return BoxShadow(
        color: context.colors.primary.opaque(
            Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.20,
            iReallyMeanIt: true),
        blurRadius: 20.0.multiplyBlur(),
        spreadRadius: -1.0.multiplyGlow(),
        offset: const Offset(0, 0),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSolid =
        InheritedGlassSurfaceStyle.maybeOf(context) == GlassSurfaceStyle.solid;

    final chip = FilterChip(
      selected: isSelected,
      onSelected: onSelected,
      avatar: avatar,
      label: AnymeXText(label),
      labelStyle: TextStyle(
        color: isSelected
            ? context.colors.onPrimary
            : context.colors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      checkmarkColor: isSelected
          ? context.colors.onPrimary
          : context.colors.onSurfaceVariant,
      backgroundColor: isSolid
          ? context.colors.secondaryContainer
          : context.colors.surfaceContainer.withValues(alpha: 0.01),
      selectedColor: context.colors.primary,
      side: BorderSide.none,
      showCheckmark: showCheck,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    );

    if (isSolid || isSelected) {
      return AnymeXBorder(
        radius: 999,
        specularColor: isSelected
            ? context.colors.onPrimary.withValues(alpha: 0.45)
            : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: [glowingShadow(context)],
          ),
          child: chip,
        ),
      );
    }

    return AnymeXGlass.surface(
      context: context,
      borderRadius: 999,
      quality: GlassQuality.standard,
      isInteractive: true,
      child: chip,
    );
  }
}

class AnymeXIconChip extends StatelessWidget {
  final Widget icon;
  final bool isSelected;
  final Function(bool e) onSelected;
  final bool showCheck;

  const AnymeXIconChip(
      {super.key,
      required this.icon,
      required this.isSelected,
      required this.onSelected,
      this.showCheck = true});

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: isSelected,
      onSelected: onSelected,
      showCheckmark: showCheck,
      label: icon,
      checkmarkColor: isSelected
          ? context.colors.onPrimary
          : context.colors.onSurfaceVariant,
      labelStyle: TextStyle(
        color: isSelected
            ? context.colors.onPrimary
            : context.colors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: context.colors.secondaryContainer,
      selectedColor: context.colors.primary,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
