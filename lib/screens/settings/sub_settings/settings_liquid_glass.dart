import 'package:anymex/controllers/liquid_glass_controller.dart';
import 'package:anymex/controllers/settings/settings.dart';
import 'package:anymex/utils/liquid_glass_config.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_section_builder.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_selectable_grid.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_tabbar.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_tile.dart';
import 'package:anymex/widgets/common/anymex_scaffold.dart';
import 'package:anymex/widgets/common/navbar/navbar_registry.dart';
import 'package:anymex/widgets/common/navbar/navbar_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class SettingsLiquidGlass extends StatefulWidget {
  final int initialTab;

  const SettingsLiquidGlass({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<SettingsLiquidGlass> createState() => _SettingsLiquidGlassState();
}

class _SettingsLiquidGlassState extends State<SettingsLiquidGlass> {
  late int _selectedTab;
  int _previewTabIndex = 1;
  late final LiquidGlassController _ctrl;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 1);
    _ctrl = Get.isRegistered<LiquidGlassController>()
        ? Get.find<LiquidGlassController>()
        : Get.put(LiquidGlassController(), permanent: true);
    registerBuiltInNavBarStyles();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<Settings>();

    return AnymeXScaffold(
      showHeader: true,
      headerTitle: 'Liquid Glass',
      headerSubtitle: 'Customize UI glass & navigation bar optics',
      body: Builder(
        builder: (ctx) {
          final headerHeight = AnymeXHeaderScope.of(ctx);
          return Obx(() {
            final tileStyle =
                settings.tileStyle == 1 ? TileStyle.modern : TileStyle.classic;
            return ListView(
              padding: EdgeInsets.fromLTRB(16, headerHeight + 8, 16, 120),
              physics: const BouncingScrollPhysics(),
              children: [
                AnymeXTabBar(
                  theme: AnymeXTabBarTheme.shapeMorph,
                  selectTabs: const ['UI Glass', 'Nav Bar'],
                  icons: const [
                    Icons.blur_on_rounded,
                    Icons.dock_rounded,
                  ],
                  selectedIndex: _selectedTab,
                  onTabSelected: (i) => setState(() => _selectedTab = i),
                ),
                const SizedBox(height: 16),
                if (_selectedTab == 0)
                  _buildUiGlassTab(context, tileStyle)
                else
                  _buildNavBarTab(context, tileStyle),
              ],
            );
          });
        },
      ),
    );
  }

  Widget _buildStripeBackdrop({
    required BuildContext context,
    required Widget child,
    double height = 140,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? const [Color(0xFF0A4D36), Color(0xFF19B87A)]
        : const [Color(0xFF12B886), Color(0xFF63E6BE)];

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _DiagonalStripesPainter(
            baseColor: colors[0],
            stripeColor: colors[1],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildUiGlassTab(BuildContext context, TileStyle tileStyle) {
    return Obx(() {
      // Touch reactive fields so preview card & sliders stay live.
      _ctrl.qualityMode.value;
      _ctrl.uiBlur.value;
      _ctrl.uiFrost.value;
      _ctrl.uiTintOpacity.value;
      _ctrl.uiThickness.value;
      _ctrl.uiRefractiveIndex.value;
      _ctrl.uiChromaticAberration.value;
      _ctrl.uiRimLight.value;
      _ctrl.uiSaturation.value;

      final qMode = LiquidGlassQualityMode.values[
          _ctrl.qualityMode.value.clamp(0, LiquidGlassQualityMode.values.length - 1)];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStripeBackdrop(
            context: context,
            height: 126,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AnymeXGlass.surface(
                  context: context,
                  borderRadius: 24,
                  quality: GlassQuality.premium,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, color: Colors.white),
                      SizedBox(width: 10),
                      Flexible(
                        child: AnymeXText(
                          'Live UI Glass Preview',
                          variant: TextVariant.semiBold,
                          size: 14,
                          color: Colors.white,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnymeXSectionBuilder(
            title: 'Rendering Quality',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnymeXSelectableGrid<int>(
                      columns: 3,
                      spacing: 6,
                      runSpacing: 6,
                      itemHeight: 42,
                      unselectedRadius: 12,
                      selectedRadius: 999,
                      selectedValue: _ctrl.qualityMode.value,
                      onSelected: _ctrl.setQualityMode,
                      items: [
                        for (final mode in LiquidGlassQualityMode.values)
                          AnymeXGridItem<int>(
                            value: mode.index,
                            label: mode.label.split(' ').first,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnymeXText(
                      qMode.description,
                      size: 12,
                      textAlign: TextAlign.center,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            title: 'Surface Optics',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile.slider(
                icon: Icons.blur_on_rounded,
                title: 'Blur',
                subtitle: 'Backdrop blur beneath glass surfaces',
                value: _ctrl.uiBlur.value,
                min: 0.0,
                max: 12.0,
                divisions: 24,
                valueTransformer: (v) => v.toStringAsFixed(1),
                style: tileStyle,
                onChanged: _ctrl.setUiBlur,
              ),
              AnymeXTile.slider(
                icon: Icons.ac_unit_rounded,
                title: 'Frost',
                subtitle: 'Milky frosted scatter over colorful art',
                value: _ctrl.uiFrost.value,
                min: 0.0,
                max: 14.0,
                divisions: 28,
                valueTransformer: (v) => v.toStringAsFixed(1),
                style: tileStyle,
                onChanged: _ctrl.setUiFrost,
              ),
              AnymeXTile.slider(
                icon: Icons.opacity_rounded,
                title: 'Tint Opacity',
                subtitle: 'Surface fill density on glass chrome',
                value: _ctrl.uiTintOpacity.value,
                min: 0.0,
                max: 0.65,
                divisions: 65,
                valueTransformer: (v) => '${(v * 100).round()}%',
                style: tileStyle,
                onChanged: _ctrl.setUiTintOpacity,
              ),
              AnymeXTile.slider(
                icon: Icons.layers_rounded,
                title: 'Glass Thickness',
                subtitle: 'Curved bevel depth for refraction',
                value: _ctrl.uiThickness.value,
                min: 8.0,
                max: 50.0,
                divisions: 42,
                valueTransformer: (v) => '${v.round()}',
                style: tileStyle,
                onChanged: _ctrl.setUiThickness,
              ),
              AnymeXTile.slider(
                icon: Icons.lens_blur_rounded,
                title: 'Refractive Index',
                subtitle: 'How strongly edges bend background light',
                value: _ctrl.uiRefractiveIndex.value,
                min: 1.0,
                max: 1.5,
                divisions: 50,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setUiRefractiveIndex,
              ),
              AnymeXTile.slider(
                icon: Icons.highlight_rounded,
                title: 'Specular Rim Light',
                subtitle: 'Brightness of the Fresnel edge highlight',
                value: _ctrl.uiRimLight.value,
                min: 0.0,
                max: 2.0,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setUiRimLight,
              ),
              AnymeXTile.slider(
                icon: Icons.gradient_rounded,
                title: 'Chromatic Aberration',
                subtitle: 'Prismatic rainbow fringe along glass rims',
                value: _ctrl.uiChromaticAberration.value,
                min: 0.0,
                max: 0.4,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setUiChromaticAberration,
              ),
              AnymeXTile.slider(
                icon: Icons.color_lens_rounded,
                title: 'Saturation',
                subtitle: 'Color vibrancy seen through the glass',
                value: _ctrl.uiSaturation.value,
                min: 0.8,
                max: 2.2,
                divisions: 28,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setUiSaturation,
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile(
                icon: Icons.restart_alt_rounded,
                title: 'Reset UI Glass Defaults',
                subtitle: 'Restore calibrated iOS 27 surface optics',
                showChevron: false,
                style: tileStyle,
                onTap: _ctrl.resetUiDefaults,
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildNavBarTab(BuildContext context, TileStyle tileStyle) {
    final previewItems = [
      NavItem(
        selectedIcon: IconlyBold.home,
        unselectedIcon: IconlyLight.home,
        label: 'Home',
        onTap: (i) => setState(() => _previewTabIndex = i),
      ),
      NavItem(
        selectedIcon: Iconsax.play_circle5,
        unselectedIcon: Iconsax.play_circle,
        label: 'Anime',
        onTap: (i) => setState(() => _previewTabIndex = i),
      ),
      NavItem(
        selectedIcon: Iconsax.book_15,
        unselectedIcon: Iconsax.book_1,
        label: 'Manga',
        onTap: (i) => setState(() => _previewTabIndex = i),
      ),
      NavItem(
        selectedIcon: IconlyBold.bookmark,
        unselectedIcon: IconlyLight.bookmark,
        label: 'Library',
        onTap: (i) => setState(() => _previewTabIndex = i),
      ),
      NavItem(
        selectedIcon: IconlyBold.search,
        unselectedIcon: IconlyLight.search,
        label: 'Search',
        onTap: (i) => setState(() => _previewTabIndex = i),
      ),
    ];

    return Obx(() {
      final presetIdx = _ctrl.navPreset.value
          .clamp(0, LiquidGlassNavPreset.values.length - 1);
      final preset = LiquidGlassNavPreset.values[presetIdx];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStripeBackdrop(
            context: context,
            height: 128,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: NavBarRegistry.buildByIndex(
                context: context,
                index: NavStyleVariant.liquidGlass.index,
                props: NavBarProps(
                  items: previewItems,
                  currentIndex:
                      _previewTabIndex.clamp(0, previewItems.length - 1),
                  isDesktop: false,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnymeXSectionBuilder(
            title: 'Presets',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnymeXSelectableGrid<int>(
                      columns: 2,
                      spacing: 6,
                      runSpacing: 6,
                      itemHeight: 42,
                      unselectedRadius: 12,
                      selectedRadius: 999,
                      selectedValue: presetIdx,
                      onSelected: (idx) => _ctrl
                          .applyNavPreset(LiquidGlassNavPreset.values[idx]),
                      items: [
                        for (final p in LiquidGlassNavPreset.values
                            .where((e) => e != LiquidGlassNavPreset.custom))
                          AnymeXGridItem<int>(
                            value: p.index,
                            label: p.label,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnymeXText(
                      preset.description,
                      size: 12,
                      textAlign: TextAlign.center,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            title: 'Layout & Behavior',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile.slider(
                icon: Icons.height_rounded,
                title: 'Bar Height',
                value: _ctrl.navHeight.value,
                min: 52.0,
                max: 74.0,
                divisions: 22,
                valueTransformer: (v) => '${v.round()} px',
                style: tileStyle,
                onChanged: _ctrl.setNavHeight,
              ),
              AnymeXTile.slider(
                icon: Icons.vertical_align_bottom_rounded,
                title: 'Bottom Margin',
                subtitle: 'Keep clearance for the overhanging droplet',
                value: _ctrl.navBottomMargin.value,
                min: 0.0,
                max: 36.0,
                divisions: 36,
                valueTransformer: (v) => '${v.round()} px',
                style: tileStyle,
                onChanged: _ctrl.setNavBottomMargin,
              ),
              AnymeXTile.slider(
                icon: Icons.compare_arrows_rounded,
                title: 'Horizontal Margin',
                value: _ctrl.navHorizontalMargin.value,
                min: 8.0,
                max: 36.0,
                divisions: 28,
                valueTransformer: (v) => '${v.round()} px',
                style: tileStyle,
                onChanged: _ctrl.setNavHorizontalMargin,
              ),
              AnymeXTile.toggle(
                icon: Icons.palette_outlined,
                title: 'Use Accent Icon Color',
                subtitle: 'Off keeps crisp white/dark icons like iOS/Morphe',
                value: _ctrl.navUseAccentIcons.value,
                style: tileStyle,
                onChanged: _ctrl.setNavUseAccentIcons,
              ),
              AnymeXTile.toggle(
                icon: Icons.radio_button_unchecked_rounded,
                title: 'Separate Last Tab Circle',
                subtitle: 'Float the last tab as its own round glass button',
                value: _ctrl.navSeparateExtraButton.value,
                style: tileStyle,
                onChanged: _ctrl.setNavSeparateExtraButton,
              ),
              AnymeXTile.toggle(
                icon: Icons.animation_rounded,
                title: 'Jelly Bounce Physics',
                subtitle: 'Native stretch & landing squish while switching tabs',
                value: _ctrl.navEnableJelly.value,
                style: tileStyle,
                onChanged: _ctrl.setNavEnableJelly,
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            title: 'Bar Glass Platter',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile.slider(
                icon: Icons.ac_unit_rounded,
                title: 'Bar Frost',
                value: _ctrl.navFrost.value,
                min: 0.0,
                max: 10.0,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(1),
                style: tileStyle,
                onChanged: _ctrl.setNavFrost,
              ),
              AnymeXTile.slider(
                icon: Icons.grain_rounded,
                title: 'Frost Opacity',
                value: _ctrl.navFrostOpacity.value,
                min: 0.0,
                max: 0.8,
                divisions: 40,
                valueTransformer: (v) => '${(v * 100).round()}%',
                style: tileStyle,
                onChanged: _ctrl.setNavFrostOpacity,
              ),
              AnymeXTile.slider(
                icon: Icons.blur_on_rounded,
                title: 'Bar Blur',
                value: _ctrl.navBlur.value,
                min: 0.0,
                max: 8.0,
                divisions: 32,
                valueTransformer: (v) => v.toStringAsFixed(1),
                style: tileStyle,
                onChanged: _ctrl.setNavBlur,
              ),
              AnymeXTile.slider(
                icon: Icons.opacity_rounded,
                title: 'Bar Tint Opacity',
                value: _ctrl.navTintOpacity.value,
                min: 0.0,
                max: 0.55,
                divisions: 55,
                valueTransformer: (v) => '${(v * 100).round()}%',
                style: tileStyle,
                onChanged: _ctrl.setNavTintOpacity,
              ),
              AnymeXTile.slider(
                icon: Icons.layers_rounded,
                title: 'Bar Thickness',
                value: _ctrl.navThickness.value,
                min: 12.0,
                max: 54.0,
                divisions: 42,
                valueTransformer: (v) => '${v.round()}',
                style: tileStyle,
                onChanged: _ctrl.setNavThickness,
              ),
              AnymeXTile.slider(
                icon: Icons.lens_blur_rounded,
                title: 'Bar Refraction',
                value: _ctrl.navRefractiveIndex.value,
                min: 1.05,
                max: 1.55,
                divisions: 50,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setNavRefractiveIndex,
              ),
              AnymeXTile.slider(
                icon: Icons.highlight_rounded,
                title: 'Bar Rim Light',
                value: _ctrl.navRimLight.value,
                min: 0.0,
                max: 2.0,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setNavRimLight,
              ),
              AnymeXTile.slider(
                icon: Icons.gradient_rounded,
                title: 'Bar Chromatic Aberration',
                value: _ctrl.navChromaticAberration.value,
                min: 0.0,
                max: 0.4,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setNavChromaticAberration,
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            title: 'Active Droplet Lens',
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile.slider(
                icon: Icons.bubble_chart_rounded,
                title: 'Warp Strength',
                subtitle: 'How dramatically the lens bends nearby icons & lines',
                value: _ctrl.lensWarpStrength.value,
                min: 0.0,
                max: 2.0,
                divisions: 40,
                valueTransformer: (v) => '${(v * 100).round()}%',
                style: tileStyle,
                onChanged: _ctrl.setLensWarpStrength,
              ),
              AnymeXTile.slider(
                icon: Icons.layers_outlined,
                title: 'Lens Thickness',
                value: _ctrl.lensThickness.value,
                min: 14.0,
                max: 56.0,
                divisions: 42,
                valueTransformer: (v) => '${v.round()}',
                style: tileStyle,
                onChanged: _ctrl.setLensThickness,
              ),
              AnymeXTile.slider(
                icon: Icons.lens_rounded,
                title: 'Lens Refraction',
                value: _ctrl.lensRefractiveIndex.value,
                min: 1.05,
                max: 1.60,
                divisions: 55,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setLensRefractiveIndex,
              ),
              AnymeXTile.slider(
                icon: Icons.highlight_rounded,
                title: 'Lens Rim Light',
                value: _ctrl.lensRimLight.value,
                min: 0.0,
                max: 2.0,
                divisions: 40,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setLensRimLight,
              ),
              AnymeXTile.slider(
                icon: Icons.gradient_rounded,
                title: 'Lens Chromatic Aberration',
                value: _ctrl.lensChromaticAberration.value,
                min: 0.0,
                max: 0.5,
                divisions: 50,
                valueTransformer: (v) => v.toStringAsFixed(2),
                style: tileStyle,
                onChanged: _ctrl.setLensChromaticAberration,
              ),
              AnymeXTile.slider(
                icon: Icons.zoom_in_rounded,
                title: 'Icon Magnification',
                value: _ctrl.lensMagnification.value,
                min: 1.0,
                max: 1.35,
                divisions: 35,
                valueTransformer: (v) => '${v.toStringAsFixed(2)}×',
                style: tileStyle,
                onChanged: _ctrl.setLensMagnification,
              ),
              AnymeXTile.slider(
                icon: Icons.open_in_full_rounded,
                title: 'Horizontal Overhang',
                value: _ctrl.lensOverhangH.value,
                min: 4.0,
                max: 22.0,
                divisions: 36,
                valueTransformer: (v) => '${v.toStringAsFixed(1)} px',
                style: tileStyle,
                onChanged: _ctrl.setLensOverhangH,
              ),
              AnymeXTile.slider(
                icon: Icons.unfold_more_rounded,
                title: 'Vertical Bulge',
                subtitle: 'How far the droplet rises above & below the bar',
                value: _ctrl.lensOverhangV.value,
                min: 0.0,
                max: 16.0,
                divisions: 32,
                valueTransformer: (v) => '${v.toStringAsFixed(1)} px',
                style: tileStyle,
                onChanged: _ctrl.setLensOverhangV,
              ),
              AnymeXTile.slider(
                icon: Icons.format_color_fill_rounded,
                title: 'Droplet Accent Tint',
                subtitle: '0% keeps pure crystal-clear glass',
                value: _ctrl.lensTintAlpha.value,
                min: 0.0,
                max: 0.35,
                divisions: 35,
                valueTransformer: (v) => '${(v * 100).round()}%',
                style: tileStyle,
                onChanged: _ctrl.setLensTintAlpha,
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnymeXSectionBuilder(
            margin: EdgeInsets.zero,
            style: tileStyle,
            children: [
              AnymeXTile(
                icon: Icons.restart_alt_rounded,
                title: 'Reset Nav Bar Defaults',
                subtitle: 'Restore Morphe Crystal preset & layout',
                showChevron: false,
                style: tileStyle,
                onTap: _ctrl.resetNavDefaults,
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _DiagonalStripesPainter extends CustomPainter {
  final Color baseColor;
  final Color stripeColor;

  const _DiagonalStripesPainter({
    required this.baseColor,
    required this.stripeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [baseColor, stripeColor],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    for (double x = -size.height; x < size.width + size.height; x += 30) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DiagonalStripesPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      oldDelegate.stripeColor != stripeColor;
}
