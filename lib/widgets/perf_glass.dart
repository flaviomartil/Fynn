import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/user_data.dart';

/// Perf rules for the liquid-glass look (audit 2026-12-21):
///
/// * Scrolling cards/headers use [glassCard]: the child's own
///   semi-transparent gradient + 1px white border carries the glass
///   look. No [BackdropFilter] — a blur pass per card re-rasterizes
///   everything behind it on every scroll frame.
/// * Sheets/menus keep real blur via [blurredSheet]: they are static
///   overlays, so the blur is paid once, not per frame.
/// * Every modal bottom sheet animates with [fynnSheetAnimation]:
///   easeOutCubic, ~260ms in, slightly faster out.
const fynnSheetAnimation = AnimationStyle(
  duration: Duration(milliseconds: 260),
  reverseDuration: Duration(milliseconds: 220),
  curve: Curves.easeOutCubic,
  reverseCurve: Curves.easeInCubic,
);

/// Glass surface without backdrop blur. [child] must paint its own
/// semi-transparent gradient + border decoration.
Widget glassCard(Widget child, double radius) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: child,
    );

/// Real backdrop blur, reserved for static overlays (sheets, menus).
Widget blurredSheet(Widget child, double radius, {double sigma = 14}) =>
    ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: child,
      ),
    );

/// Avatar image decoded at 2x its display size instead of full
/// resolution (profile photos/asset avatars are far larger than the
/// 36-96px slots they render in).
ImageProvider avatarProvider(String? photo, String? avatarId, double size) =>
    ResizeImage(
      (photo != null
          ? MemoryImage(base64Decode(photo))
          : AssetImage(UserProfile.avatarAsset(avatarId))) as ImageProvider,
      width: (size * 2).round(),
      height: (size * 2).round(),
    );
