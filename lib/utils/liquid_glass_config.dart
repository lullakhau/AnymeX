import 'dart:math' as math;

import 'package:anymex/controllers/liquid_glass_controller.dart';
import 'package:anymex/controllers/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Centralized iOS 27 Liquid Glass helpers calibrated for AnymeX.
///
/// Reads live customisation values from [LiquidGlassController] when registered
/// and falls back cleanly to the Morphe Crystal defaults otherwise.
class AnymeXGlass {
  AnymeXGlass._();

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static bool get isOled =>
      Get.isRegistered<ThemeController>() && Get.find<ThemeController>().isOled;

  static GlassQuality resolveQuality(GlassQuality requested) {
    final ctrl = LiquidGlassController.maybe;
    if (ctrl == null) return requested;
    return ctrl.resolveChromeQuality(requested);
  }

  /// Returns calibrated iOS 27 [LiquidGlassSettings] matching AnymeX's theme
  /// and live UI customisation settings.
  static LiquidGlassSettings settings(
    BuildContext context, {
    bool clear = false,
    double? glassOpacity,
    Color? tintColor,
  }) {
    final dark = isDark(context);
    final colors = Theme.of(context).colorScheme;
    final ctrl = LiquidGlassController.maybe;

    if (clear) {
      return tintColor != null
          ? LiquidGlassSettings.ios27Clear.copyWith(glassColor: tintColor)
          : LiquidGlassSettings.ios27Clear;
    }

    final base = dark
        ? LiquidGlassSettings.ios27Dark
        : LiquidGlassSettings.ios27Light;

    final resolvedTint = tintColor ??
        (glassOpacity != null
            ? (isOled && dark
                ? Colors.black.withValues(alpha: glassOpacity)
                : colors.surfaceContainer.withValues(alpha: glassOpacity))
            : (ctrl != null
                ? (dark
                    ? Color.fromRGBO(255, 255, 255, ctrl.uiTintOpacity.value)
                    : Color.fromRGBO(248, 248, 248,
                        (ctrl.uiTintOpacity.value * 2.2).clamp(0.0, 0.9)))
                : base.glassColor));

    if (ctrl == null) {
      return base.copyWith(glassColor: resolvedTint);
    }

    return base.copyWith(
      glassColor: resolvedTint,
      blur: ctrl.uiBlur.value,
      frost: ctrl.uiFrost.value,
      thickness: ctrl.uiThickness.value,
      refractiveIndex: ctrl.uiRefractiveIndex.value,
      chromaticAberration: ctrl.uiChromaticAberration.value,
      rimLight: ctrl.uiRimLight.value,
      saturation: ctrl.uiSaturation.value,
    );
  }

  /// Smoked-crystal translucent settings for the floating bottom navigation
  /// bar and sub-pills, driven live by [LiquidGlassController].
  static LiquidGlassSettings navBarSettings(BuildContext context) {
    final dark = isDark(context);
    final ctrl = LiquidGlassController.maybe;

    final frost = ctrl?.navFrost.value ?? (dark ? 2.2 : 2.5);
    final frostOpacity = ctrl?.navFrostOpacity.value ?? (dark ? 0.22 : 0.25);
    final blur = ctrl?.navBlur.value ?? 1.6;
    final tintOpacity = ctrl?.navTintOpacity.value ?? (dark ? 0.16 : 0.22);
    final thickness = ctrl?.navThickness.value ?? 36.0;
    final refractiveIndex = ctrl?.navRefractiveIndex.value ?? 1.28;
    final rimLight = ctrl?.navRimLight.value ?? (dark ? 1.35 : 1.25);
    final chromaticAberration = ctrl?.navChromaticAberration.value ?? 0.06;

    if (dark) {
      return LiquidGlassSettings(
        glassColor: const Color(0xFF0E1014).withValues(alpha: tintOpacity),
        saturation: 1.35,
        blur: blur,
        blurWeight: 1.2,
        frost: frost,
        frostOpacity: frostOpacity,
        frostClamp: -0.25,
        frostWeight: 1.0,
        thickness: thickness,
        refractiveIndex: refractiveIndex,
        lensModel: GlassLensModel.paraxial,
        lightAngle: math.pi / 2,
        lightIntensity: 0.14,
        ambientStrength: 0.04,
        fresnelStrength: 0.35,
        chromaticAberration: chromaticAberration,
        edgeAbsorption: 0.04,
        rimShade: 1.0,
        rimShadeEnds: 0.2,
        rimLight: rimLight,
        bodyShade: 0.12,
        shadowElevation: 0,
        sizeAdaptive: true,
      );
    }

    return LiquidGlassSettings(
      glassColor: Colors.white
          .withValues(alpha: (tintOpacity * 1.4).clamp(0.0, 0.85)),
      saturation: 1.5,
      blur: blur,
      blurWeight: 1.0,
      frost: frost,
      frostOpacity: frostOpacity,
      frostClamp: 0.35,
      frostWeight: 1.5,
      thickness: thickness,
      refractiveIndex: refractiveIndex,
      lensModel: GlassLensModel.paraxial,
      lightAngle: math.pi / 2,
      lightIntensity: 0.16,
      ambientStrength: 0.04,
      fresnelStrength: 0.35,
      chromaticAberration: chromaticAberration,
      edgeAbsorption: 0.035,
      rimShade: 1.0,
      rimShadeEnds: 0.25,
      rimLight: rimLight,
      shadow: const [
        BoxShadow(
          color: Color(0x18000000),
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ],
      sizeAdaptive: true,
    );
  }

  /// High-curvature crystal-clear droplet lens settings for the active tab
  /// indicator (`_UILiquidLensView`-style dome with real edge refraction,
  /// crisp double specular rim, and subtle prismatic dispersion).
  static LiquidGlassSettings indicatorSettings(
    BuildContext context, {
    double? thickness,
    double? refractiveIndex,
    double? chromaticAberration,
  }) {
    final ctrl = LiquidGlassController.maybe;
    return LiquidGlassSettings(
      glassColor: const Color(0x00FFFFFF),
      bodyMode: GlassBodyMode.clear,
      blur: 0.0,
      frost: 0.0,
      saturation: 1.12,
      thickness: thickness ?? ctrl?.lensThickness.value ?? 36.0,
      refractiveIndex:
          refractiveIndex ?? ctrl?.lensRefractiveIndex.value ?? 1.30,
      lensModel: GlassLensModel.paraxial,
      lightAngle: math.pi / 2,
      lightIntensity: 0.22,
      ambientStrength: 0.05,
      fresnelStrength: 0.45,
      chromaticAberration:
          chromaticAberration ?? ctrl?.lensChromaticAberration.value ?? 0.14,
      edgeAbsorption: 0.0,
      rimShade: 1.0,
      rimShadeEnds: 0.45,
      rimLight: ctrl?.lensRimLight.value ?? 1.45,
      shadowElevation: 0,
    );
  }

  /// Optical warp profile for the active droplet lens, scaled by
  /// [LiquidGlassController.lensWarpStrength].
  static IndicatorLensOptics indicatorLens() {
    final ctrl = LiquidGlassController.maybe;
    final w = ctrl?.lensWarpStrength.value ?? 1.0;
    if (w <= 0.01) return IndicatorLensOptics.disabled;
    return IndicatorLensOptics(
      contentDisplacement: -19.0 * w,
      contentBevel: 12.5,
      backdropDisplacement: 11.5 * w,
      backdropBevel: 38.0,
      ovalization: 0.55,
      aberration: 3.0 * w,
      aberrationBand: 14.0,
    );
  }

  /// Renders a refractive Liquid Glass surface using [AdaptiveGlass].
  static Widget surface({
    required BuildContext context,
    required Widget child,
    double borderRadius = 24,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    LiquidGlassSettings? glassSettings,
    GlassQuality quality = GlassQuality.standard,
    bool useOwnLayer = true,
    bool isInteractive = false,
    bool clear = false,
    double? glassOpacity,
    Color? tintColor,
    Border? border,
    List<BoxShadow>? boxShadow,
    Clip clipBehavior = Clip.antiAlias,
    bool platformViewBackdrop = false,
  }) {
    final content =
        padding != null ? Padding(padding: padding, child: child) : child;

    final resolvedSettings = glassSettings ??
        settings(
          context,
          clear: clear,
          glassOpacity: glassOpacity,
          tintColor: tintColor,
        );

    final effectiveQuality = resolveQuality(quality);

    Widget glass = AdaptiveGlass(
      shape: LiquidRoundedSuperellipse(borderRadius: borderRadius),
      settings: resolvedSettings,
      quality: effectiveQuality,
      useOwnLayer: useOwnLayer,
      isInteractive: isInteractive,
      clipBehavior: clipBehavior,
      platformViewBackdrop: platformViewBackdrop,
      child: content,
    );

    if (border != null || boxShadow != null) {
      glass = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: border,
          boxShadow: boxShadow,
        ),
        child: glass,
      );
    }

    if (margin != null) {
      glass = Padding(padding: margin, child: glass);
    }

    return glass;
  }

  /// Renders a floating circular or capsule Liquid Glass pill button/container.
  static Widget pill({
    required BuildContext context,
    required Widget child,
    double borderRadius = 999,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    GlassQuality quality = GlassQuality.premium,
    bool isInteractive = true,
    double? glassOpacity,
    VoidCallback? onTap,
  }) {
    final dark = isDark(context);
    final widget = surface(
      context: context,
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      quality: quality,
      isInteractive: isInteractive,
      glassOpacity: glassOpacity,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.16 : 0.08),
          blurRadius: 18,
          offset: const Offset(0, 4),
        ),
      ],
      child: child,
    );

    if (onTap == null) return widget;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: widget,
      ),
    );
  }
}
