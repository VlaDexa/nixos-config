{
  den.aspects.base.nixos = {
    # Set your time zone.
    time.timeZone = "Europe/Ljubljana";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocales = [
      "ru_RU.UTF-8/UTF-8"
    ];
    i18n.extraLocaleSettings = {
      LC_TIME = "sl_SI.UTF-8";
      LC_MONETARY = "sl_SI.UTF-8";
      LC_NUMERIC = "sl_SI.UTF-8";
      LC_MESSAGES = "en_US.UTF-8";
    };
  };
}
