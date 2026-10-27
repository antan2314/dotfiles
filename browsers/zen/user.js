// Zen prefs for the rice. user.js is re-applied at every startup, so these win over about:config.
// To change one for good, edit it here, not in about:config.

// Load chrome/userChrome.css (off by default).
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Zen's own theme prefs (defaults: "AccentColor", -1, 8).
user_pref("zen.theme.accent-color", "#f39a4b");
user_pref("zen.theme.border-radius", 0);              // square corners
user_pref("zen.theme.content-element-separation", 6); // gap around the page = Krohnkite's 6px
