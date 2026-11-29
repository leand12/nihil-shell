# qt.nix

{ config, pkgs, lib, ... }:
let
    colors = config.lib.stylix.colors;
    fonts = config.stylix.fonts;
    size = toString fonts.sizes.applications;

    # One qt6ct palette row, in QPalette::ColorRole order. Mapped like Stylix's
    # kdeglobals, so plain Qt apps match KDE apps; `text` changes per state.
    row = text: lib.concatMapStringsSep ", " (name: "#ff${colors.${name}}")
    [
        text     # WindowText
        "base01" # Button
        "base03" # Light
        "base02" # Midlight
        "base00" # Dark
        "base02" # Mid
        text     # Text
        "base07" # BrightText
        text     # ButtonText
        "base00" # Base
        "base00" # Window
        "base00" # Shadow
        "base0D" # Highlight
        "base00" # HighlightedText
        text     # Link
        text     # LinkVisited
        "base01" # AlternateBase
        "base00" # NoRole
        "base01" # ToolTipBase
        "base05" # ToolTipText
        "base04" # PlaceholderText
    ];
in
{
    # The Hyprland session runs Qt apps with qt6ct and Fusion (session-env.nix).
    # Stylix themes Qt through Kvantum, which Fusion overrides, and with Plasma
    # enabled it switches to KDE's platform theme and drops qt6ct altogether, so
    # plain Qt apps came out in Qt's light default palette. Configure qt6ct here
    # instead. Plasma sessions use KDE's platform theme and never read it.
    stylix.targets.qt.enable = false;

    home.packages =
    [
        pkgs.qt6Packages.qt6ct
    ];

    xdg.configFile."qt6ct/colors/nihil.conf".text = ''
        [ColorScheme]
        active_colors=${row "base05"}
        disabled_colors=${row "base03"}
        inactive_colors=${row "base05"}
    '';

    xdg.configFile."qt6ct/qt6ct.conf".text = ''
        [Appearance]
        color_scheme_path=${config.xdg.configHome}/qt6ct/colors/nihil.conf
        custom_palette=true
        icon_theme=${config.gtk.iconTheme.name}
        standard_dialogs=default
        style=Fusion

        [Fonts]
        fixed="${fonts.monospace.name},${size}"
        general="${fonts.sansSerif.name},${size}"
    '';
}
