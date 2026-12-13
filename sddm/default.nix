{ pkgs, ... }:

let
  # Dieselbe Oberfläche wie der Quickshell-Lockscreen.
  orbital = pkgs.runCommandLocal "sddm-theme-orbital" { } ''
    dir=$out/share/sddm/themes/orbital
    mkdir -p $dir
    cp ${./Main.qml} $dir/Main.qml
    cp ${./metadata.desktop} $dir/metadata.desktop
    cp ${../environment/modules/lock/Orbital.qml} $dir/Orbital.qml
    cp ${../environment/modules/lock/Outfit-Black.ttf} $dir/Outfit-Black.ttf
    cp ${../environment/modules/lock/LICENSE.orbital} $dir/LICENSE
  '';
in
{
  environment.systemPackages = [ orbital ];

  services.displayManager.sddm = {
    enable = true;
    package = pkgs.kdePackages.sddm;
    wayland.enable = true;
    wayland.compositor = "kwin";
    theme = "orbital";
  };
}
