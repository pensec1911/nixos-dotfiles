{ pkgs, ...}:

{
  programs.git = {
    enable = true;
    settings = {
      user.Name = "paulDev2911";
      user.Email = "ph24311@tutamail.com";
    };
    # GPG-signed commits/tags (key registered on GitHub)
    signing = {
      key = "644FBACF1189E45C";
      signByDefault = true;
    };
  };
}
