import 'package:flutter/material.dart' show Color;

/// Raw colour values. Only [AppColors] reads these, so a rebrand / new theme
/// means changing the values here (and maybe which palette colour a role in
/// [AppColors] points to). Screens never use [AppPalette] directly.
class AppPalette {
  // Brand blue
  static const Color blue = Color(0xFF1F4FE0);
  static const Color blueDark = Color(0xFF1C49CE);
  static const Color blueLight = Color(0xFF9DB0F2);
  static const Color blueTint = Color(0xFFDDE4FB);
  static const Color lavenderTint = Color(0xFFE4E1FB);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color ink = Color(0xFF111111); // headings
  static const Color slate = Color(0xFF1D2430); // body text
  static const Color grey = Color(0xFF7C8591); // secondary text
  static const Color greyMid = Color(0xFF8A9099); // inactive tabs
  static const Color greyLine = Color(0xFFD8E1EA); // borders
  static const Color greyDivider = Color(0xFFE6E8EC);
  static const Color stone = Color(0xFFE9E8E3); // muted fills
  static const Color paper = Color(0xFFF5F5F2); // page background

  // Status
  static const Color green = Color(0xFF1E8E3E);
  static const Color greenBright = Color(0xFF16A34A);
  static const Color greenTint = Color(0xFFD9EADF);
  static const Color greenBanner = Color(0xFF1A9A52);
  static const Color teal = Color(0xFF27C2A0);
  static const Color red = Color(0xFFF44336);
  static const Color redDeep = Color(0xFFD92D20);
  static const Color redTint = Color(0xFFFDE5E3);

  // Tags
  static const Color orange = Color(0xFFD46A12);
  static const Color orangeTint = Color(0xFFFBE7D6);
  static const Color purple = Color(0xFF8E3AB5);
  static const Color purpleTint = Color(0xFFF0E1F6);

  // Card chip
  static const Color goldLight = Color(0xFFF3DA8C);
  static const Color gold = Color(0xFFC9A24A);

  // People
  static const Color pink = Color(0xFFF2508B);
  static const Color cyan = Color(0xFF2CC8E0);
  static const Color salmon = Color(0xFFF7A07A);
  static const Color amber = Color(0xFFFBBF24);
  static const Color lime = Color(0xFFB8E831);
  static const Color sky = Color(0xFF93C5FD);

  static const Color transparent = Color(0x00000000);
}

/// Colours by ROLE. Every widget uses these, never a raw `Color(0x...)`.
///
/// To change the look later:
/// - new brand colour -> change [AppPalette] values
/// - one role only (e.g. headings) -> point that role at another palette colour
class AppColors {
  // ---------------- Brand ----------------
  static const Color primaryColor = AppPalette.blue;
  static const Color primaryDark = AppPalette.blueDark; // gradients
  static const Color primaryDisabled = AppPalette.blueLight;
  static const Color primaryTint = AppPalette.blueTint; // light blue tiles
  static const Color accentTint = AppPalette.lavenderTint; // circle card glow
  static const List<Color> primaryGradient = [primaryDark, primaryColor];

  // ---------------- Backgrounds ----------------
  static const Color backgroundColor = AppPalette.paper; // page
  static const Color surface = AppPalette.white; // cards, sheets, fields
  static const Color surfaceMuted = AppPalette.stone; // grey chips, search box

  // ---------------- Text & icons ----------------
  static const Color textHeading = AppPalette.ink; // titles, names
  static const Color textPrimary = AppPalette.slate; // body text, icons
  static const Color textHint = AppPalette.grey; // secondary text, hints
  static const Color textLink = primaryColor; // "Review", "Connect"
  /// Text / icons on any filled colour (blue button, green banner, logos).
  static const Color onColor = AppPalette.white;

  // ---------------- Lines ----------------
  static const Color borderColor = AppPalette.greyLine;
  static const Color dividerColor = AppPalette.greyDivider;

  // ---------------- Status ----------------
  static const Color success = AppPalette.green;
  static const Color successTint = AppPalette.greenTint;
  static const List<Color> successGradient = [
    AppPalette.greenBanner,
    AppPalette.teal,
  ];
  static const Color reward = AppPalette.greenBright; // "6% back"
  static const Color error = AppPalette.red;
  static const Color destructiveText = AppPalette.redDeep; // "Decline request"
  static const Color destructiveTint = AppPalette.redTint; // red icon tiles

  // ---------------- Tags (card perks) ----------------
  static const Color tagGreen = success;
  static const Color tagGreenTint = successTint;
  static const Color tagBlue = primaryColor;
  static const Color tagBlueTint = primaryTint;
  static const Color tagOrange = AppPalette.orange;
  static const Color tagOrangeTint = AppPalette.orangeTint;
  static const Color tagPurple = AppPalette.purple;
  static const Color tagPurpleTint = AppPalette.purpleTint;

  // ---------------- Buttons ----------------
  static const Color buttonPrimary = primaryColor;
  static const Color buttonPrimaryText = onColor;
  static const Color buttonDisabled = primaryDisabled;
  static const Color buttonDisabledText = onColor;
  static const Color buttonSecondary = surfaceMuted; // "Requested", "Invite"
  static const Color buttonSecondaryText = textPrimary;

  // ---------------- Navigation ----------------
  static const Color tabActive = primaryColor;
  static const Color tabActiveText = onColor;
  static const Color tabInactive = AppPalette.greyMid;

  // ---------------- Effects ----------------
  static const Color shadow = AppPalette.black; // use with .withAlpha()
  static const Color scrim = AppPalette.black; // dark overlay on photos
  static const Color snackbar = AppPalette.ink;
  static const Color snackbarSuccess = primaryColor;
  static const Color snackbarError = error;
  static const Color transparent = AppPalette.transparent;

  // ---------------- Cards & people ----------------
  static const List<Color> cardChipGradient = [
    AppPalette.goldLight,
    AppPalette.gold,
  ];
  static const List<Color> cardFallbackGradient = [
    AppPalette.slate,
    Color(0xFF3A4352),
  ];
  static const Color cardPatternAccent = Color(0x33FFFFFF);
  static const Color storeFallback = AppPalette.slate;

  /// Avatar backgrounds; text on them uses [textPrimary].
  static const List<Color> avatarPalette = [
    AppPalette.pink,
    AppPalette.cyan,
    AppPalette.salmon,
    AppPalette.amber,
    AppPalette.lime,
    AppPalette.sky,
  ];
}

/// Third-party brand colours. These follow the brand's own guidelines, not
/// our theme, so they don't change with it.
class BrandColors {
  static const Color whatsApp = Color(0xFF25D366);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color googleRedDark = Color(0xFFC5221F);
  static const Color googleYellow = Color(0xFFFBBC04);
}

/// Colours inside drawn illustrations (onboarding art, setup step art).
/// Kept apart so they can change with the artwork, separately from the UI.
class IllustrationColors {
  static const Color navy = Color(0xFF16205A);
  static const Color navyDark = Color(0xFF0B1035);
  static const Color ring = Color(0xFFE7E7E2);
  static const Color cardDark = Color(0xFF151A24);
  static const Color cardSlate = Color(0xFF2B3140);
  static const Color cardEmerald = Color(0xFF0F7B5B);
  static const Color cardPurple = Color(0xFF7A2E8E);
  static const List<Color> cardBlack = [Color(0xFF1F2A2A), Color(0xFF070B0B)];
  static const List<Color> cardSilver = [Color(0xFFB9B9B5), Color(0xFF9C9C98)];
  static const Color chipSilver = Color(0xFFE9E7DF);
  static const Color chipGold = Color(0xFFE4C76B);
  static const Color accentLime = Color(0xFFB4E33D);
  static const Color accentGreen = Color(0xFF7BC47F);
  static const Color personPink = Color(0xFFE5397A);
  static const Color personCyan = Color(0xFF20B8D8);
  static const Color personAmber = Color(0xFFF5A524);
  static const Color personLime = Color(0xFFA6D93A);
  static const Color personTeal = Color(0xFF2EC4B6);
  static const Color personOrange = Color(0xFFF4A261);
  static const Color personRose = Color(0xFFE63971);
}
