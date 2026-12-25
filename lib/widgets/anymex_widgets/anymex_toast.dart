import 'dart:async';

import 'package:anymex/utils/function.dart';
import 'package:anymex/utils/liquid_glass_config.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_animated_logo.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:flutter/material.dart';
import 'package:anymex/utils/theme_extensions.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class AnymeXToast {
  static SnackbarController? _activeSnackbar;

  static void show({
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    final context = Get.context;
    if (context == null) return;

    final activeSnackbar = _activeSnackbar;
    if (activeSnackbar != null) {
      unawaited(activeSnackbar.close(withAnimations: false));
      _activeSnackbar = null;
    }

    final colorScheme = context.colors;

    final controller = Get.showSnackbar(
      GetSnackBar(
        snackPosition:
            context.isPortrait ? SnackPosition.BOTTOM : SnackPosition.TOP,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        duration: duration,
        messageText: Column(
          children: [
            AnymeXGlass.surface(
              context: context,
              borderRadius: 999,
              quality: GlassQuality.premium,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.opaque(0.14),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: AnymeXAnimatedLogo(
                        size: 26,
                        autoPlay: true,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  12.width(),
                  Flexible(
                    child: AnymeXText(
                      message,
                      size: 13,
                      color: colorScheme.onSurface,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    _activeSnackbar = controller;
    unawaited(
      controller.future.whenComplete(() {
        if (identical(_activeSnackbar, controller)) {
          _activeSnackbar = null;
        }
      }),
    );
  }
}
