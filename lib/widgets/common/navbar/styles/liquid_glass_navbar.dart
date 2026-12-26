import 'package:anymex/controllers/liquid_glass_controller.dart';
import 'package:anymex/utils/liquid_glass_config.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:anymex/widgets/common/navbar/navbar_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class LiquidGlassNavBarStyle extends NavBarStyleDef {
  @override
  String get id => 'liquidGlass';

  @override
  String get displayName => 'Liquid Glass (iOS 27)';

  @override
  String get description =>
      'Real Impeller shader-based Liquid Glass tab bar with overhanging crystal droplet lens, optical warping, and full live customisation.';

  @override
  Widget buildNavBar(BuildContext context, NavBarProps props) {
    return _LiquidGlassNavBar(
      items: props.items,
      currentIndex: props.currentIndex,
      isDesktop: props.isDesktop,
      margin: props.margin,
      borderRadius: props.borderRadius,
    );
  }
}

class _LiquidGlassNavBar extends StatefulWidget {
  final List<NavItem> items;
  final int currentIndex;
  final bool isDesktop;
  final EdgeInsets? margin;
  final BorderRadius? borderRadius;

  const _LiquidGlassNavBar({
    required this.items,
    required this.currentIndex,
    required this.isDesktop,
    this.margin,
    this.borderRadius,
  });

  @override
  State<_LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<_LiquidGlassNavBar> {
  int _lastPillIndex = 0;

  bool _hasStandalone(LiquidGlassController? ctrl) =>
      (ctrl?.navSeparateExtraButton.value ?? true) && widget.items.length >= 4;

  int _pillItemCount(LiquidGlassController? ctrl) =>
      _hasStandalone(ctrl) ? widget.items.length - 1 : widget.items.length;

  int get _standaloneIndex => widget.items.length - 1;

  @override
  void initState() {
    super.initState();
    final pillCount = _pillItemCount(LiquidGlassController.maybe);
    if (widget.items.isNotEmpty && widget.currentIndex < pillCount) {
      _lastPillIndex = widget.currentIndex.clamp(0, pillCount - 1);
    }
  }

  @override
  void didUpdateWidget(_LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pillCount = _pillItemCount(LiquidGlassController.maybe);
    if (widget.items.isNotEmpty && widget.currentIndex < pillCount) {
      _lastPillIndex = widget.currentIndex.clamp(0, pillCount - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final ctrl = LiquidGlassController.maybe;
    if (ctrl == null) {
      return _buildBar(context, null);
    }

    return Obx(() {
      // Touch all reactive properties so live sliders update instantly.
      ctrl.qualityMode.value;
      ctrl.navPreset.value;
      ctrl.navHeight.value;
      ctrl.navBottomMargin.value;
      ctrl.navHorizontalMargin.value;
      ctrl.navFrost.value;
      ctrl.navFrostOpacity.value;
      ctrl.navBlur.value;
      ctrl.navTintOpacity.value;
      ctrl.navThickness.value;
      ctrl.navRefractiveIndex.value;
      ctrl.navRimLight.value;
      ctrl.navChromaticAberration.value;
      ctrl.lensThickness.value;
      ctrl.lensRefractiveIndex.value;
      ctrl.lensChromaticAberration.value;
      ctrl.lensRimLight.value;
      ctrl.lensWarpStrength.value;
      ctrl.lensOverhangH.value;
      ctrl.lensOverhangV.value;
      ctrl.lensMagnification.value;
      ctrl.lensTintAlpha.value;
      ctrl.navUseAccentIcons.value;
      ctrl.navSeparateExtraButton.value;
      ctrl.navEnableJelly.value;
      return _buildBar(context, ctrl);
    });
  }

  Widget _buildBar(BuildContext context, LiquidGlassController? ctrl) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bottomPadding =
        widget.isDesktop ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final horizontalMargin = widget.isDesktop
        ? (widget.margin?.left ?? 16.0)
        : (ctrl?.navHorizontalMargin.value ?? 16.0);
    final extraBottom = ctrl?.navBottomMargin.value ?? 12.0;
    final rawBottomMargin = widget.margin != null
        ? (bottomPadding + extraBottom)
        : (bottomPadding + extraBottom);
    final bottomMargin =
        widget.isDesktop ? rawBottomMargin : rawBottomMargin.clamp(8.0, 120.0);

    final finalMargin = EdgeInsets.only(
      left: horizontalMargin,
      right: horizontalMargin,
      bottom: bottomMargin,
      top: widget.isDesktop ? 0.0 : 12.0,
    );

    if (widget.isDesktop) {
      return _buildDesktopLayout(context, theme, isDark, finalMargin, ctrl);
    }

    final barHeight = ctrl?.navHeight.value ?? 60.0;
    final useAccentIcons = ctrl?.navUseAccentIcons.value ?? false;
    final enableJelly = ctrl?.navEnableJelly.value ?? true;
    final overhangH = ctrl?.lensOverhangH.value ?? 14.0;
    final overhangV = ctrl?.lensOverhangV.value ?? 10.5;
    final magnification = ctrl?.lensMagnification.value ?? 1.18;
    final lensTintAlpha = ctrl?.lensTintAlpha.value ?? 0.0;
    final barQuality = AnymeXGlass.resolveQuality(GlassQuality.premium);

    final currentItem =
        (widget.currentIndex >= 0 && widget.currentIndex < widget.items.length)
            ? widget.items[widget.currentIndex]
            : null;
    final hasSubWidget = currentItem != null &&
        (currentItem.subWidget != null ||
            (currentItem.subItems != null && currentItem.subItems!.isNotEmpty));

    final baseIconColor = isDark ? Colors.white : const Color(0xFF0E0E12);
    final activeColor =
        useAccentIcons ? theme.colorScheme.primary : baseIconColor;
    final inactiveColor = baseIconColor.withValues(alpha: isDark ? 0.80 : 0.68);

    final hasStandalone = _hasStandalone(ctrl);
    final pillItemCount = _pillItemCount(ctrl);
    final isStandaloneActive =
        hasStandalone && widget.currentIndex == _standaloneIndex;
    final activeTabIndex = (isStandaloneActive
            ? _lastPillIndex
            : widget.currentIndex)
        .clamp(0, pillItemCount - 1);

    final tabs = List<GlassTab>.generate(pillItemCount, (index) {
      final item = widget.items[index];
      return GlassTab(
        icon: item.altIcon ??
            Icon(
              item.unselectedIcon,
              size: item.iconSize ?? 22,
            ),
        activeIcon: item.altIcon ??
            Icon(
              item.selectedIcon,
              size: item.iconSize ?? 22,
            ),
        label: item.label,
        semanticsIdentifier: 'nav_${item.label.toLowerCase()}',
      );
    });

    final extraButton = hasStandalone
        ? GlassTabBarExtraButton(
            size: barHeight,
            placement: GlassExtraButtonPlacement.right,
            label: widget.items[_standaloneIndex].label,
            selected: isStandaloneActive,
            iconColor: isStandaloneActive ? activeColor : inactiveColor,
            onTap: () {
              if (!isStandaloneActive) {
                HapticFeedback.lightImpact();
              }
              widget.items[_standaloneIndex].onTap(_standaloneIndex);
            },
            icon: widget.items[_standaloneIndex].altIcon ??
                Icon(
                  isStandaloneActive
                      ? widget.items[_standaloneIndex].selectedIcon
                      : widget.items[_standaloneIndex].unselectedIcon,
                  size: widget.items[_standaloneIndex].iconSize ?? 22,
                ),
          )
        : null;

    final subWidgetSection = hasSubWidget
        ? _buildSubWidgetSection(context, theme, isDark, currentItem, ctrl)
        : null;

    final indicatorColor = lensTintAlpha <= 0.005
        ? Colors.transparent
        : theme.colorScheme.primary.withValues(alpha: lensTintAlpha);

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: GlassTabBar.bottom(
        tabs: tabs,
        selectedIndex: activeTabIndex,
        onTabSelected: (index) {
          _lastPillIndex = index;
          if (widget.currentIndex != index) {
            HapticFeedback.lightImpact();
          }
          widget.items[index].onTap(index);
        },
        extraButton: extraButton,
        barHeight: barHeight,
        spacing: 8,
        horizontalPadding: horizontalMargin,
        verticalPadding: bottomMargin,
        quality: barQuality,
        backgroundQuality: barQuality,
        settings: AnymeXGlass.navBarSettings(context),
        indicatorSettings: AnymeXGlass.indicatorSettings(context),
        indicatorColor: indicatorColor,
        indicatorPinchStrength: enableJelly ? 0.45 : 0.0,
        indicatorExpansion: EdgeInsets.symmetric(
          horizontal: overhangH,
          vertical: overhangV,
        ),
        indicatorJelly: enableJelly
            ? IndicatorJellyPhysics.native
            : IndicatorJellyPhysics.disabled,
        indicatorLens: AnymeXGlass.indicatorLens(),
        magnification: magnification,
        showIndicator: !isStandaloneActive,
        glowOpacity: 0.45,
        selectedIconColor: activeColor,
        unselectedIconColor: inactiveColor,
        selectedLabelColor: activeColor,
        unselectedLabelColor: inactiveColor,
        selectedLabelStyle: const TextStyle(
          fontSize: 10.5,
          fontFamily: 'Linotte',
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 10.5,
          fontFamily: 'Linotte',
          fontWeight: FontWeight.w500,
        ),
        bottomAccessory: subWidgetSection,
        bottomAccessoryEnabled: hasSubWidget,
        bottomAccessorySpacing: 12,
      ),
    );
  }

  Widget _buildSubWidgetSection(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    NavItem currentItem,
    LiquidGlassController? ctrl,
  ) {
    if (currentItem.subWidget != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: currentItem.subWidget!,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AnymeXGlass.surface(
        context: context,
        borderRadius: 999,
        quality: GlassQuality.premium,
        glassSettings: AnymeXGlass.navBarSettings(context),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final sub in currentItem.subItems!)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildSubNavItem(theme, isDark, sub, ctrl),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubNavItem(
    ThemeData theme,
    bool isDark,
    NavItem sub,
    LiquidGlassController? ctrl,
  ) {
    final active = sub.isSelected;
    final useAccentIcons = ctrl?.navUseAccentIcons.value ?? false;
    final baseColor = isDark ? Colors.white : const Color(0xFF0E0E12);
    final activeColor = useAccentIcons ? theme.colorScheme.primary : baseColor;
    final inactiveColor = baseColor.withValues(alpha: isDark ? 0.74 : 0.65);
    final color = active ? activeColor : inactiveColor;

    return Tooltip(
      message: sub.label,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          sub.onTap(0);
        },
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: isDark ? 0.16 : 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? activeColor.withValues(alpha: 0.30)
                  : Colors.transparent,
              width: 0.75,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? sub.selectedIcon : sub.unselectedIcon,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 5),
              AnymeXText(
                sub.label,
                size: 11,
                variant: active ? TextVariant.semiBold : TextVariant.regular,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    EdgeInsets finalMargin,
    LiquidGlassController? ctrl,
  ) {
    final itemCount = widget.items.length;
    final radiusValue = widget.borderRadius?.topLeft.x ?? 28.0;
    final useAccentIcons = ctrl?.navUseAccentIcons.value ?? false;
    final baseColor = isDark ? Colors.white : const Color(0xFF0E0E12);
    final activeColor = useAccentIcons ? theme.colorScheme.primary : baseColor;
    final inactiveColor = baseColor.withValues(alpha: isDark ? 0.78 : 0.65);

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: finalMargin,
        child: GlassContainer(
          useOwnLayer: true,
          quality: AnymeXGlass.resolveQuality(GlassQuality.premium),
          settings: AnymeXGlass.navBarSettings(context),
          shape: LiquidRoundedSuperellipse(borderRadius: radiusValue),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(itemCount, (index) {
              final item = widget.items[index];
              final isSelected = widget.currentIndex == index;
              final color = isSelected ? activeColor : inactiveColor;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < itemCount - 1 ? 6.0 : 0.0,
                ),
                child: InkWell(
                  onTap: () {
                    if (!isSelected) {
                      HapticFeedback.lightImpact();
                    }
                    item.onTap(index);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withValues(alpha: isDark ? 0.16 : 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? activeColor.withValues(alpha: 0.30)
                            : Colors.transparent,
                        width: 0.75,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        item.altIcon ??
                            Icon(
                              isSelected
                                  ? item.selectedIcon
                                  : item.unselectedIcon,
                              color: color,
                              size: item.iconSize ?? 22,
                            ),
                        const SizedBox(height: 3),
                        AnymeXText(
                          item.label,
                          size: 10.5,
                          variant: isSelected
                              ? TextVariant.semiBold
                              : TextVariant.regular,
                          color: color,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
