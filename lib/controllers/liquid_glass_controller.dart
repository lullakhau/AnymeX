import 'package:anymex/database/data_keys/keys.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

enum LiquidGlassNavPreset {
  morpheCrystal('Morphe Crystal', 'Clear droplet lens over smoked glass'),
  ios27Smoked('iOS 27 Smoked', 'Balanced frost with curved-rim refraction'),
  pureClear('Pure Clear', 'Ultra-transparent crystal glass & high warp'),
  frostedGlow('Frosted Glow', 'Softer frosted bar with accented droplet'),
  custom('Custom', 'Fine-tuned manually with sliders below');

  final String label;
  final String description;
  const LiquidGlassNavPreset(this.label, this.description);
}

enum LiquidGlassQualityMode {
  premium('Premium (Impeller)', 'Full multi-pass refraction & lens warp'),
  standard('Standard', 'Single-pass shader (lighter GPU cost)'),
  minimal('Minimal', 'Simple blur fallback (battery saver)');

  final String label;
  final String description;
  const LiquidGlassQualityMode(this.label, this.description);

  GlassQuality get quality => switch (this) {
        LiquidGlassQualityMode.premium => GlassQuality.premium,
        LiquidGlassQualityMode.standard => GlassQuality.standard,
        LiquidGlassQualityMode.minimal => GlassQuality.minimal,
      };
}

class LiquidGlassController extends GetxController {
  static LiquidGlassController? get maybe =>
      Get.isRegistered<LiquidGlassController>()
          ? Get.find<LiquidGlassController>()
          : null;

  // ── UI Glass settings ──────────────────────────────────────────────────────
  final RxInt qualityMode = 0.obs; // 0 = premium, 1 = standard, 2 = minimal
  final RxDouble uiBlur = 0.6.obs;
  final RxDouble uiFrost = 4.0.obs;
  final RxDouble uiTintOpacity = 0.12.obs;
  final RxDouble uiThickness = 32.0.obs;
  final RxDouble uiRefractiveIndex = 1.24.obs;
  final RxDouble uiChromaticAberration = 0.02.obs;
  final RxDouble uiRimLight = 1.20.obs;
  final RxDouble uiSaturation = 1.40.obs;

  // ── NavBar preset & geometry ───────────────────────────────────────────────
  final RxInt navPreset = 0.obs; // LiquidGlassNavPreset.morpheCrystal
  final RxDouble navHeight = 60.0.obs;
  final RxDouble navBottomMargin = 12.0.obs;
  final RxDouble navHorizontalMargin = 16.0.obs;

  // ── NavBar platter optics ──────────────────────────────────────────────────
  final RxDouble navFrost = 2.2.obs;
  final RxDouble navFrostOpacity = 0.22.obs;
  final RxDouble navBlur = 1.6.obs;
  final RxDouble navTintOpacity = 0.16.obs;
  final RxDouble navThickness = 36.0.obs;
  final RxDouble navRefractiveIndex = 1.28.obs;
  final RxDouble navRimLight = 1.35.obs;
  final RxDouble navChromaticAberration = 0.06.obs;

  // ── NavBar active droplet lens optics ──────────────────────────────────────
  final RxDouble lensThickness = 36.0.obs;
  final RxDouble lensRefractiveIndex = 1.30.obs;
  final RxDouble lensChromaticAberration = 0.14.obs;
  final RxDouble lensRimLight = 1.45.obs;
  final RxDouble lensWarpStrength = 1.0.obs;
  final RxDouble lensOverhangH = 14.0.obs;
  final RxDouble lensOverhangV = 10.5.obs;
  final RxDouble lensMagnification = 1.18.obs;
  final RxDouble lensTintAlpha = 0.0.obs;

  // ── NavBar behavior toggles ────────────────────────────────────────────────
  final RxBool navUseAccentIcons = false.obs;
  final RxBool navSeparateExtraButton = true.obs;
  final RxBool navEnableJelly = true.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  void _load() {
    qualityMode.value = UISettingsKeys.lgQualityMode.get<int>(0);
    uiBlur.value = UISettingsKeys.lgUiBlur.get<double>(0.6);
    uiFrost.value = UISettingsKeys.lgUiFrost.get<double>(4.0);
    uiTintOpacity.value = UISettingsKeys.lgUiTintOpacity.get<double>(0.12);
    uiThickness.value = UISettingsKeys.lgUiThickness.get<double>(32.0);
    uiRefractiveIndex.value =
        UISettingsKeys.lgUiRefractiveIndex.get<double>(1.24);
    uiChromaticAberration.value =
        UISettingsKeys.lgUiChromaticAberration.get<double>(0.02);
    uiRimLight.value = UISettingsKeys.lgUiRimLight.get<double>(1.20);
    uiSaturation.value = UISettingsKeys.lgUiSaturation.get<double>(1.40);

    navPreset.value = UISettingsKeys.lgNavPreset.get<int>(0);
    navHeight.value = UISettingsKeys.lgNavHeight.get<double>(60.0);
    navBottomMargin.value = UISettingsKeys.lgNavBottomMargin.get<double>(12.0);
    navHorizontalMargin.value =
        UISettingsKeys.lgNavHorizontalMargin.get<double>(16.0);

    navFrost.value = UISettingsKeys.lgNavFrost.get<double>(2.2);
    navFrostOpacity.value = UISettingsKeys.lgNavFrostOpacity.get<double>(0.22);
    navBlur.value = UISettingsKeys.lgNavBlur.get<double>(1.6);
    navTintOpacity.value = UISettingsKeys.lgNavTintOpacity.get<double>(0.16);
    navThickness.value = UISettingsKeys.lgNavThickness.get<double>(36.0);
    navRefractiveIndex.value =
        UISettingsKeys.lgNavRefractiveIndex.get<double>(1.28);
    navRimLight.value = UISettingsKeys.lgNavRimLight.get<double>(1.35);
    navChromaticAberration.value =
        UISettingsKeys.lgNavChromaticAberration.get<double>(0.06);

    lensThickness.value = UISettingsKeys.lgLensThickness.get<double>(36.0);
    lensRefractiveIndex.value =
        UISettingsKeys.lgLensRefractiveIndex.get<double>(1.30);
    lensChromaticAberration.value =
        UISettingsKeys.lgLensChromaticAberration.get<double>(0.14);
    lensRimLight.value = UISettingsKeys.lgLensRimLight.get<double>(1.45);
    lensWarpStrength.value =
        UISettingsKeys.lgLensWarpStrength.get<double>(1.0);
    lensOverhangH.value = UISettingsKeys.lgLensOverhangH.get<double>(14.0);
    lensOverhangV.value = UISettingsKeys.lgLensOverhangV.get<double>(10.5);
    lensMagnification.value =
        UISettingsKeys.lgLensMagnification.get<double>(1.18);
    lensTintAlpha.value = UISettingsKeys.lgLensTintAlpha.get<double>(0.0);

    navUseAccentIcons.value =
        UISettingsKeys.lgNavUseAccentIcons.get<bool>(false);
    navSeparateExtraButton.value =
        UISettingsKeys.lgNavSeparateExtraButton.get<bool>(true);
    navEnableJelly.value = UISettingsKeys.lgNavEnableJelly.get<bool>(true);
  }

  GlassQuality get resolvedQuality {
    final idx = qualityMode.value
        .clamp(0, LiquidGlassQualityMode.values.length - 1);
    return LiquidGlassQualityMode.values[idx].quality;
  }

  GlassQuality resolveChromeQuality(GlassQuality requested) {
    final max = resolvedQuality;
    if (max == GlassQuality.minimal) return GlassQuality.minimal;
    if (max == GlassQuality.standard && requested == GlassQuality.premium) {
      return GlassQuality.standard;
    }
    return requested;
  }

  void _setDouble(RxDouble rx, UISettingsKeys key, double val,
      {bool markCustomNav = false}) {
    rx.value = val;
    key.set(val);
    if (markCustomNav && navPreset.value != LiquidGlassNavPreset.custom.index) {
      navPreset.value = LiquidGlassNavPreset.custom.index;
      UISettingsKeys.lgNavPreset.set(navPreset.value);
    }
  }

  void _setBool(RxBool rx, UISettingsKeys key, bool val) {
    rx.value = val;
    key.set(val);
  }

  // UI setters
  void setQualityMode(int mode) {
    final clamped = mode.clamp(0, LiquidGlassQualityMode.values.length - 1);
    qualityMode.value = clamped;
    UISettingsKeys.lgQualityMode.set(clamped);
  }

  void setUiBlur(double v) => _setDouble(uiBlur, UISettingsKeys.lgUiBlur, v);
  void setUiFrost(double v) => _setDouble(uiFrost, UISettingsKeys.lgUiFrost, v);
  void setUiTintOpacity(double v) =>
      _setDouble(uiTintOpacity, UISettingsKeys.lgUiTintOpacity, v);
  void setUiThickness(double v) =>
      _setDouble(uiThickness, UISettingsKeys.lgUiThickness, v);
  void setUiRefractiveIndex(double v) =>
      _setDouble(uiRefractiveIndex, UISettingsKeys.lgUiRefractiveIndex, v);
  void setUiChromaticAberration(double v) => _setDouble(
      uiChromaticAberration, UISettingsKeys.lgUiChromaticAberration, v);
  void setUiRimLight(double v) =>
      _setDouble(uiRimLight, UISettingsKeys.lgUiRimLight, v);
  void setUiSaturation(double v) =>
      _setDouble(uiSaturation, UISettingsKeys.lgUiSaturation, v);

  // NavBar setters
  void setNavHeight(double v) =>
      _setDouble(navHeight, UISettingsKeys.lgNavHeight, v);
  void setNavBottomMargin(double v) =>
      _setDouble(navBottomMargin, UISettingsKeys.lgNavBottomMargin, v);
  void setNavHorizontalMargin(double v) =>
      _setDouble(navHorizontalMargin, UISettingsKeys.lgNavHorizontalMargin, v);
  void setNavFrost(double v) =>
      _setDouble(navFrost, UISettingsKeys.lgNavFrost, v, markCustomNav: true);
  void setNavFrostOpacity(double v) => _setDouble(
      navFrostOpacity, UISettingsKeys.lgNavFrostOpacity, v,
      markCustomNav: true);
  void setNavBlur(double v) =>
      _setDouble(navBlur, UISettingsKeys.lgNavBlur, v, markCustomNav: true);
  void setNavTintOpacity(double v) => _setDouble(
      navTintOpacity, UISettingsKeys.lgNavTintOpacity, v,
      markCustomNav: true);
  void setNavThickness(double v) => _setDouble(
      navThickness, UISettingsKeys.lgNavThickness, v,
      markCustomNav: true);
  void setNavRefractiveIndex(double v) => _setDouble(
      navRefractiveIndex, UISettingsKeys.lgNavRefractiveIndex, v,
      markCustomNav: true);
  void setNavRimLight(double v) => _setDouble(
      navRimLight, UISettingsKeys.lgNavRimLight, v,
      markCustomNav: true);
  void setNavChromaticAberration(double v) => _setDouble(
      navChromaticAberration, UISettingsKeys.lgNavChromaticAberration, v,
      markCustomNav: true);

  // Lens setters
  void setLensThickness(double v) => _setDouble(
      lensThickness, UISettingsKeys.lgLensThickness, v,
      markCustomNav: true);
  void setLensRefractiveIndex(double v) => _setDouble(
      lensRefractiveIndex, UISettingsKeys.lgLensRefractiveIndex, v,
      markCustomNav: true);
  void setLensChromaticAberration(double v) => _setDouble(
      lensChromaticAberration, UISettingsKeys.lgLensChromaticAberration, v,
      markCustomNav: true);
  void setLensRimLight(double v) => _setDouble(
      lensRimLight, UISettingsKeys.lgLensRimLight, v,
      markCustomNav: true);
  void setLensWarpStrength(double v) => _setDouble(
      lensWarpStrength, UISettingsKeys.lgLensWarpStrength, v,
      markCustomNav: true);
  void setLensOverhangH(double v) => _setDouble(
      lensOverhangH, UISettingsKeys.lgLensOverhangH, v,
      markCustomNav: true);
  void setLensOverhangV(double v) => _setDouble(
      lensOverhangV, UISettingsKeys.lgLensOverhangV, v,
      markCustomNav: true);
  void setLensMagnification(double v) => _setDouble(
      lensMagnification, UISettingsKeys.lgLensMagnification, v,
      markCustomNav: true);
  void setLensTintAlpha(double v) => _setDouble(
      lensTintAlpha, UISettingsKeys.lgLensTintAlpha, v,
      markCustomNav: true);

  // Toggles
  void setNavUseAccentIcons(bool v) =>
      _setBool(navUseAccentIcons, UISettingsKeys.lgNavUseAccentIcons, v);
  void setNavSeparateExtraButton(bool v) => _setBool(
      navSeparateExtraButton, UISettingsKeys.lgNavSeparateExtraButton, v);
  void setNavEnableJelly(bool v) =>
      _setBool(navEnableJelly, UISettingsKeys.lgNavEnableJelly, v);

  void applyNavPreset(LiquidGlassNavPreset preset) {
    navPreset.value = preset.index;
    UISettingsKeys.lgNavPreset.set(preset.index);

    switch (preset) {
      case LiquidGlassNavPreset.morpheCrystal:
        _applyNavValues(
          frost: 2.2,
          frostOpacity: 0.22,
          blur: 1.6,
          tintOpacity: 0.16,
          thickness: 36.0,
          refractiveIndex: 1.28,
          rimLight: 1.35,
          chromaticAberration: 0.06,
          lensThick: 36.0,
          lensRefr: 1.30,
          lensCA: 0.14,
          lensRim: 1.45,
          warp: 1.0,
          overhangH: 14.0,
          overhangV: 10.5,
          mag: 1.18,
          lensTint: 0.0,
        );
      case LiquidGlassNavPreset.ios27Smoked:
        _applyNavValues(
          frost: 6.5,
          frostOpacity: 0.42,
          blur: 0.8,
          tintOpacity: 0.14,
          thickness: 32.0,
          refractiveIndex: 1.24,
          rimLight: 1.15,
          chromaticAberration: 0.0,
          lensThick: 28.0,
          lensRefr: 1.17,
          lensCA: 0.0,
          lensRim: 1.05,
          warp: 0.85,
          overhangH: 11.0,
          overhangV: 8.0,
          mag: 1.16,
          lensTint: 0.0,
        );
      case LiquidGlassNavPreset.pureClear:
        _applyNavValues(
          frost: 0.0,
          frostOpacity: 0.0,
          blur: 0.6,
          tintOpacity: 0.04,
          thickness: 42.0,
          refractiveIndex: 1.35,
          rimLight: 1.60,
          chromaticAberration: 0.14,
          lensThick: 44.0,
          lensRefr: 1.36,
          lensCA: 0.22,
          lensRim: 1.65,
          warp: 1.35,
          overhangH: 16.0,
          overhangV: 12.0,
          mag: 1.22,
          lensTint: 0.0,
        );
      case LiquidGlassNavPreset.frostedGlow:
        _applyNavValues(
          frost: 7.5,
          frostOpacity: 0.50,
          blur: 3.0,
          tintOpacity: 0.22,
          thickness: 30.0,
          refractiveIndex: 1.20,
          rimLight: 1.20,
          chromaticAberration: 0.04,
          lensThick: 30.0,
          lensRefr: 1.22,
          lensCA: 0.08,
          lensRim: 1.25,
          warp: 0.75,
          overhangH: 12.0,
          overhangV: 9.0,
          mag: 1.15,
          lensTint: 0.16,
        );
      case LiquidGlassNavPreset.custom:
        break;
    }
  }

  void _applyNavValues({
    required double frost,
    required double frostOpacity,
    required double blur,
    required double tintOpacity,
    required double thickness,
    required double refractiveIndex,
    required double rimLight,
    required double chromaticAberration,
    required double lensThick,
    required double lensRefr,
    required double lensCA,
    required double lensRim,
    required double warp,
    required double overhangH,
    required double overhangV,
    required double mag,
    required double lensTint,
  }) {
    _setDouble(navFrost, UISettingsKeys.lgNavFrost, frost);
    _setDouble(navFrostOpacity, UISettingsKeys.lgNavFrostOpacity, frostOpacity);
    _setDouble(navBlur, UISettingsKeys.lgNavBlur, blur);
    _setDouble(navTintOpacity, UISettingsKeys.lgNavTintOpacity, tintOpacity);
    _setDouble(navThickness, UISettingsKeys.lgNavThickness, thickness);
    _setDouble(
        navRefractiveIndex, UISettingsKeys.lgNavRefractiveIndex, refractiveIndex);
    _setDouble(navRimLight, UISettingsKeys.lgNavRimLight, rimLight);
    _setDouble(navChromaticAberration,
        UISettingsKeys.lgNavChromaticAberration, chromaticAberration);
    _setDouble(lensThickness, UISettingsKeys.lgLensThickness, lensThick);
    _setDouble(
        lensRefractiveIndex, UISettingsKeys.lgLensRefractiveIndex, lensRefr);
    _setDouble(
        lensChromaticAberration, UISettingsKeys.lgLensChromaticAberration, lensCA);
    _setDouble(lensRimLight, UISettingsKeys.lgLensRimLight, lensRim);
    _setDouble(lensWarpStrength, UISettingsKeys.lgLensWarpStrength, warp);
    _setDouble(lensOverhangH, UISettingsKeys.lgLensOverhangH, overhangH);
    _setDouble(lensOverhangV, UISettingsKeys.lgLensOverhangV, overhangV);
    _setDouble(lensMagnification, UISettingsKeys.lgLensMagnification, mag);
    _setDouble(lensTintAlpha, UISettingsKeys.lgLensTintAlpha, lensTint);
  }

  void resetUiDefaults() {
    setQualityMode(0);
    setUiBlur(0.6);
    setUiFrost(4.0);
    setUiTintOpacity(0.12);
    setUiThickness(32.0);
    setUiRefractiveIndex(1.24);
    setUiChromaticAberration(0.02);
    setUiRimLight(1.20);
    setUiSaturation(1.40);
  }

  void resetNavDefaults() {
    applyNavPreset(LiquidGlassNavPreset.morpheCrystal);
    setNavHeight(60.0);
    setNavBottomMargin(12.0);
    setNavHorizontalMargin(16.0);
    setNavUseAccentIcons(false);
    setNavSeparateExtraButton(true);
    setNavEnableJelly(true);
  }
}
