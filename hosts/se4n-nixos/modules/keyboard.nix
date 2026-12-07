{ pkgs, ... }:

{
  services.xserver.xkb = {
    layout = "us_br";
    variant = "";

    extraLayouts.us_br = {
      description = "English (US, Brazilian International)";
      languages = [
        "eng"
        "por"
      ];

      symbolsFile = pkgs.writeText "us_br" ''
        default partial alphanumeric_keys
        xkb_symbols "basic" {
          include "us(intl)"
          include "level3(ralt_switch)"

          name[Group1] = "English (US, Brazilian International)";

          replace key <AB03> {
            type[Group1] = "FOUR_LEVEL_ALPHABETIC",
            symbols[Group1] = [ c, C, ccedilla, Ccedilla ]
          };
        };
      '';
    };
  };
}
