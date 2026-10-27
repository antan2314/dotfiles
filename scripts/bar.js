// Builds the dwm-style top bar on every screen, using Plasma's desktop scripting API.
// Run it with scripts/bar.sh, which defines KEEP_BOTTOM before this file's contents.
//
// Layout: [tags + window title ............ cpu | vol | mem | clock | now playing] [tray, main screen only]

// Panel Colorizer settings. It merges these over its own defaults, so only our changes are listed.
// sourceType 0 = custom hex color.
const colorizerSettings = {
    panel: { normal: { enabled: true, backgroundColor: { enabled: true, sourceType: 0, custom: "#16181c", alpha: 1 } } },
    nativePanel: { background: { enabled: false, opacity: 0, shadow: false } }, // hide Plasma's own panel SVG
    widgets: { normal: { enabled: false } },     // our widgets draw themselves
    trayWidgets: { normal: { enabled: false } },
};

// System tray: only these stay on the bar, the rest live behind the tray's ^ arrow.
// Volume and media are already in the status text. App icons use their StatusNotifierItem Id.
const trayShown = ["org.kde.plasma.notifications", "org.kde.plasma.networkmanagement"];
const trayHidden = [
    "org.kde.kdeconnect", "org.kde.plasma.vault", "org.kde.plasma.cameraindicator", "org.kde.plasma.clipboard",
    "org.kde.plasma.devicenotifier", "org.kde.plasma.manage-inputmethod", "org.kde.plasma.mediacontroller",
    "org.kde.plasma.keyboardlayout", "org.kde.plasma.printmanager", "org.kde.plasma.keyboardindicator",
    "org.kde.plasma.weather", "org.kde.plasma.bluetooth", "org.kde.kscreen", "org.kde.plasma.volume",
    "org.kde.plasma.battery", "org.kde.plasma.brightness",
    // apps
    "NordVPN", "blueman", "toolbox", "spotify-client", "Discover Notifier_org.kde.DiscoverNotifier",
    "Xwayland Video Bridge",
];

// Remove earlier copies of this bar so re-running doesn't stack them, plus every other panel,
// except bottom panels when KEEP_BOTTOM is set (the old dock stays as a safety net while testing).
for (const p of panels()) {
    const isBar = p.widgets("org.dotfiles.dwmtags").length > 0;
    if (isBar || !(KEEP_BOTTOM && p.location === "bottom")) {
        p.remove();
    }
}

for (let s = 0; s < screenCount; s++) {
    const bar = new Panel("org.kde.panel");
    bar.screen = s;
    bar.location = "top";
    bar.height = 24;
    bar.floating = false;
    bar.hiding = "none";
    bar.lengthMode = "fill";
    bar.opacity = "opaque";

    bar.addWidget("org.dotfiles.dwmtags");
    bar.addWidget("org.dotfiles.dwmstatus");
    if (s === 0) { // screen 0 is the main screen
        const tray = bar.addWidget("org.kde.plasma.systemtray");
        tray.currentConfigGroup = ["General"];
        tray.writeConfig("shownItems", trayShown);
        tray.writeConfig("hiddenItems", trayHidden);
    }

    const colorizer = bar.addWidget("luisbocanegra.panel.colorizer");
    colorizer.currentConfigGroup = ["General"];
    colorizer.writeConfig("hideWidget", true);        // no icon of its own in the bar
    colorizer.writeConfig("enableDBusService", false); // skips its background Python D-Bus service
    colorizer.writeConfig("globalSettings", JSON.stringify(colorizerSettings));

    print("bar " + bar.id + " on screen " + s + "\n");
}
