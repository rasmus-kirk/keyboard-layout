# XKB ignores klfc key types because rules/base and rules/evdev do not register them.
# The module adds the type lines to its xkb dir, which xkb.dir and XKB_CONFIG_ROOT point at.
self: {
  config,
  pkgs,
  lib,
  ...
}:
with lib; let
  cfg = config.kirk.keyboardLayout;
  layoutJson = importJSON "${self}/${cfg.layout}.json";

  xmlDescription = escapeXML cfg.description;

  registryEntry = ''
    <layout>
      <configItem>
        <name>${cfg.layout}</name>
        <shortDescription>${cfg.layout}</shortDescription>
        <description>${xmlDescription}</description>
        <languageList>
          ${concatMapStrings (language: "<iso639Id>${language}</iso639Id>") cfg.languages}
        </languageList>
      </configItem>
      <variantList>
        ${concatMapStrings (variant: "<variant><configItem><name>${variant}</name><description>${xmlDescription} (${variant})</description></configItem></variant>") cfg.variants}
      </variantList>
    </layout>
  '';

  typeRules = pkgs.writeText "${cfg.layout}-type-rules" ''

    ! layout = types
      ${cfg.layout} = +${cfg.layout}

    ! layout[1] = types
      ${cfg.layout} = +${cfg.layout}:1

    ! layout[2] = types
      ${cfg.layout} = +${cfg.layout}:2

    ! layout[3] = types
      ${cfg.layout} = +${cfg.layout}:3

    ! layout[4] = types
      ${cfg.layout} = +${cfg.layout}:4
  '';

  xkbDir = pkgs.runCommand "xkb-${cfg.layout}" {} ''
    cp -rL ${pkgs.xkeyboard_config}/etc/X11/xkb $out
    chmod -R u+w $out
    cp ${cfg.package}/symbols/${cfg.layout} $out/symbols/${cfg.layout}
    cp ${cfg.package}/types/${cfg.layout} $out/types/${cfg.layout}

    for rules in base evdev; do
      substituteInPlace $out/rules/$rules.xml --replace-fail '</layoutList>' ${escapeShellArg "${registryEntry}</layoutList>"}

      # Patch the xkb rules so the klfc-generated key types are actually picked up.
      cat ${typeRules} >> $out/rules/$rules
    done
  '';
in {
  options.kirk.keyboardLayout = {
    enable = mkEnableOption "custom klfc-compiled XKB keyboard layout";

    layout = mkOption {
      type = types.str;
      default = "rk";
      description = "Layout name; must match a symbols/<name> and types/<name> in `package`.";
    };

    package = mkOption {
      type = types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.${cfg.layout};
      defaultText = literalExpression "keyboard-layout.packages.\${pkgs.stdenv.hostPlatform.system}.\${config.kirk.keyboardLayout.layout}";
      description = "klfc-built layout package providing symbols/<layout> and types/<layout>.";
    };

    description = mkOption {
      type = types.str;
      default = layoutJson.fullName;
      defaultText = literalMD "`fullName` of `<layout>.json` in this flake.";
      description = "Human-readable layout description for the XKB registry.";
    };

    languages = mkOption {
      type = types.listOf types.str;
      default = ["eng"];
      description = "Languages declared for the layout in the XKB registry.";
    };

    variants = mkOption {
      type = types.listOf types.str;
      default = map (variant: variant.name) (layoutJson.variants or []);
      defaultText = literalMD "The names in `variants` of `<layout>.json` in this flake.";
      description = "Variants of the layout in `package` that the XKB registry lists.";
    };
  };

  config = mkIf cfg.enable {
    services.xserver.xkb = {
      layout = cfg.layout;
      dir = xkbDir;
    };

    environment.sessionVariables.XKB_CONFIG_ROOT = config.services.xserver.xkb.dir;
  };
}
