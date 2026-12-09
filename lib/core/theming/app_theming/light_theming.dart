import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:flutter/material.dart';

/// Legacy entry point kept for existing callers. The real theme now
/// lives in [ThemingManager] so light and dark share one token set.
ThemeData buildLightTheming({Color? seedColor}) => ThemingManager.light();
