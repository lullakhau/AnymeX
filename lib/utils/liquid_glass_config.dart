import 'package:anymex/controllers/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Centralized iOS 27 Liquid Glass helpers calibrated for AnymeX.
///
/// Honors OLED mode, light/dark brightness, and `liquid_glass_widgets`
/// quality tiers:
/// - [GlassQuality.premium] for persistent navigation chrome, overlays, and
///   hero interactive lenses.
/// - [GlassQuality.standard] for standalone body surfaces and pills.
/// - [GlassQuality.minimal] for shader-free fallback in dense or low-power UI.
class AnymeXGlass {
  AnymeXGlass._();

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static bool get isOled =>
      Get.isRegistered<ThemeController>() && Get.find<ThemeController>().isOled;

  /// Returns calibrated iOS 27 [LiquidGlassSettings] matching AnymeX's theme.
  static LiquidGlassSettings settings(
    BuildContext context, {
    bool clear = false,
    double? glassOpacity,
    Color? tintColor,
  }) {
    final dark = isDark(context);
    final colors = Theme.of(context).colorScheme;
    final base = clear
        ? LiquidGlassSettings.ios27Clear
        : (dark
            ? LiquidGlassSettings.ios27Dark
            : LiquidGlassSettings.ios27Light);

    if (tintColor != null) {
      return base.copyWith(glassColor: tintColor);
    }

    if (glassOpacity != null) {
      final surfaceTint = isOled && dark
          ? Colors.black.withValues(alpha: glassOpacity)
          : colors.surfaceContainer.withValues(alpha: glassOpacity);
      return base.copyWith(glassColor: surfaceTint);
    }

    return base;
  }

  /// Returns calibrated indicator settings for tab bars and segmented pills.
  static LiquidGlassSettings indicatorSettings(
    BuildContext context, {
    double thickness = 5,
    double refractiveIndex = 1.04,
    double chromaticAberration = 0.0,
  }) {
    return AnimatedGlassIndicator.baseIndicatorSettings.copyWith(
      thickness: thickness,
      refractiveIndex: refractiveIndex,
      chromaticAberration: chromaticAberration,
    );
  }

  /// Renders a refractive Liquid Glass surface using [AdaptiveGlass].
  ///
  /// Use [quality] = [GlassQuality.premium] only for persistent navigation
  /// chrome, transient overlays (dialogs, sheets, toasts, menus), or hero
  /// controls. Use [GlassQuality.standard] for standalone body pills/cards.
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
    final content = padding != null
        ? Padding(padding: padding, child: child)
        : child;

    final resolvedSettings = glassSettings ??
        settings(
          context,
          clear: clear,
          glassOpacity: glassOpacity,
          tintColor: tintColor,
        );

    Widget glass = AdaptiveGlass(
      shape: LiquidRoundedSuperellipse(borderRadius: borderRadius),
      settings: resolvedSettings,
      quality: quality,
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
