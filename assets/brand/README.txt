GALLA – ICON & SPLASH FILES
===========================

Colours
  Indigo (background)  #24306B
  Saffron (coin)       #F2A20C
  Cream (cash box)     #F6F4EF
  Font for "Galla"     Space Grotesk Bold

Files
  playstore_icon_512.png          Play Console > Store listing > App icon (512x512, no transparency)
  ic_launcher_foreground_432.png  Adaptive icon foreground (transparent, safe-zone fitted)
  Adaptive icon background         plain colour #24306B (no image needed)
  ic_launcher_legacy_192.png      Old Android (below 8.0) launcher icon
  splash_logo_1024.png            Splash logo (transparent; sized for Android 12 round mask)
  splash_branding_swtnoa.png      "SWTNOA" shown at the bottom of the splash
  logo_mark_1024.png              Full-size logo for in-app use, store graphics, social
  galla_icon.svg                  Source (the G uses Space Grotesk Bold – convert to outlines in a design tool before editing)

Flutter setup (pubspec.yaml)
----------------------------
flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/brand/playstore_icon_512.png"
  adaptive_icon_background: "#24306B"
  adaptive_icon_foreground: "assets/brand/ic_launcher_foreground_432.png"

flutter_native_splash:
  color: "#24306B"
  image: assets/brand/splash_logo_1024.png
  branding: assets/brand/splash_branding_swtnoa.png
  branding_mode: bottom
  android_12:
    color: "#24306B"
    image: assets/brand/splash_logo_1024.png
    branding: assets/brand/splash_branding_swtnoa.png

Run:  dart run flutter_launcher_icons  &&  dart run flutter_native_splash:create

Splash design (see canvas "Splash screen"): logo, "Galla" in Space Grotesk Bold white,
tagline "Shop khata & udhaar book" (#C3C9E6), "SWTNOA" at the bottom.
Note: Android 12+ system splash shows only logo + branding; show the full
splash (with name + tagline) as the first Flutter screen for ~1 second.
