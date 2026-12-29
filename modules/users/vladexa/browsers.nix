{
  den.aspects.vladexa.homeManager = { config, pkgs, ... }: {
    programs = {
      firefox = {
        enable = true;
        configPath = "${config.xdg.configHome}/mozilla/firefox";
        profiles.vladexa = {
          isDefault = true;
          search = {
            default = "ddg";
            force = true;
          };
          settings."extensions.autoDisableScopes" = 0;
          settings."dom.events.dataTransfer.imageAsFile.enabled" = true;
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            bitwarden
            indie-wiki-buddy
            privacy-badger
            react-devtools
            sponsorblock
            # ublock-origin
            adnauseam
          ];
        };
        languagePacks = [
          "en-US"
          "ru"
          "sl"
        ];
      };

      chromium = {
        enable = true;
        extensions = [
          "fkagelmloambgokoeokbpihmgpkbgbfm" # Indie Wiki Buddy
          "kcpfnbjlimolkcjllfooaipdpdjmjigg" # Linkumori
          "pkehgijcmpdhfbdbbnkijodmdjhbjlgp" # Privacy Badger
          "fmkadmapgofadopljbjfkapdkoienihi" # React DevTools
          "anmmhkomejbdklkhoiloeaehppaffmdf" # React Scan
          "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
          "kdbmhfkmnlmbkgbabkdealhhbfhlmmon" # SteamDB
          "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite
        ];
        dictionaries = with pkgs; [
          hunspellDictsChromium.en_US
        ];
        commandLineArgs = [
          "--enable-features=VaapiVideoDecoder,VaapiIgnoreDriverChecks,Vulkan,DefaultANGLEVulkan,VulkanFromANGLE,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL"
          "--ozone-platform=wayland"
        ];
      };
    };
  };
}
