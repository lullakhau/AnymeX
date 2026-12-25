import 'package:anymex/utils/liquid_glass_config.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:anymex/widgets/common/navbar/navbar_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class LiquidGlassNavBarStyle extends NavBarStyleDef {
  @override
  String get id => 'liquidGlass';

  @override
  String get displayName => 'Liquid Glass (iOS 27)';

  @override
  String get description =>
      'Real shader-based iOS 27 Liquid Glass tab bar with optical refraction, jelly lens physics, and specular highlights.';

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

  bool get _hasStandalone => widget.items.length >= 4;
  int get _pillItemCount =>
      _hasStandalone ? widget.items.length - 1 : widget.items.length;
  int get _standaloneIndex => widget.items.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty && widget.currentIndex < _pillItemCount) {
      _lastPillIndex = widget.currentIndex.clamp(0, _pillItemCount - 1);
    }
  }

  @override
  void didUpdateWidget(_LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isNotEmpty && widget.currentIndex < _pillItemCount) {
      _lastPillIndex = widget.currentIndex.clamp(0, _pillItemCount - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bottomPadding =
        widget.isDesktop ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final horizontalMargin =
        widget.isDesktop ? (widget.margin?.left ?? 16.0) : 16.0;
    final bottomMargin = widget.margin != null
        ? (widget.margin!.bottom + bottomPadding)
        : (bottomPadding + 8.0);

    final finalMargin = EdgeInsets.only(
      left: horizontalMargin,
      right: horizontalMargin,
      bottom: bottomMargin,
      top: widget.isDesktop ? 0.0 : 6.0,
    );

    if (widget.isDesktop) {
      return _buildDesktopLayout(context, theme, isDark, finalMargin);
    }

    final currentItem =
        (widget.currentIndex >= 0 && widget.currentIndex < widget.items.length)
            ? widget.items[widget.currentIndex]
            : null;
    final hasSubWidget = currentItem != null &&
        (currentItem.subWidget != null ||
            (currentItem.subItems != null && currentItem.subItems!.isNotEmpty));

    final activeColor = theme.colorScheme.primary;
    final inactiveColor =
        theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.68 : 0.60);

    final isStandaloneActive =
        _hasStandalone && widget.currentIndex == _standaloneIndex;
    final activeTabIndex = (isStandaloneActive
            ? _lastPillIndex
            : widget.currentIndex)
        .clamp(0, _pillItemCount - 1);

    final tabs = List<GlassTab>.generate(_pillItemCount, (index) {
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

    final extraButton = _hasStandalone
        ? GlassTabBarExtraButton(
            size: 62,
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
        ? _buildSubWidgetSection(context, theme, isDark, currentItem)
        : null;

    final glassSettings = AnymeXGlass.settings(context);

    final indicatorColor = theme.colorScheme.primary.withValues(
      alpha: isDark ? 0.22 : 0.14,
    );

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
        barHeight: 62,
        spacing: 8,
        horizontalPadding: horizontalMargin,
        verticalPadding: bottomMargin,
        quality: GlassQuality.premium,
        settings: glassSettings,
        indicatorSettings: AnymeXGlass.indicatorSettings(context),
        indicatorColor: indicatorColor,
        indicatorJelly: IndicatorJellyPhysics.native,
        indicatorLens: IndicatorLensOptics.native,
        showIndicator: !isStandaloneActive,
        glowOpacity: 0.65,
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
        bottomAccessorySpacing: 8,
      ),
    );
  }

  Widget _buildSubWidgetSection(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    NavItem currentItem,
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
                  child: _buildSubNavItem(theme, isDark, sub),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubNavItem(ThemeData theme, bool isDark, NavItem sub) {
    final active = sub.isSelected;
    final activeColor = theme.colorScheme.primary;
    final inactiveColor =
        theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.72 : 0.65);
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
                ? theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.22 : 0.14,
                  )
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? theme.colorScheme.primary.withValues(alpha: 0.35)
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
  ) {
    final itemCount = widget.items.length;
    final radiusValue = widget.borderRadius?.topLeft.x ?? 28.0;
    final glassSettings = AnymeXGlass.settings(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor =
        theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.68 : 0.60);

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: finalMargin,
        child: GlassContainer(
          useOwnLayer: true,
          quality: GlassQuality.premium,
          settings: glassSettings,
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
                          ? theme.colorScheme.primary.withValues(
                              alpha: isDark ? 0.22 : 0.14,
                            )
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.35)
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
