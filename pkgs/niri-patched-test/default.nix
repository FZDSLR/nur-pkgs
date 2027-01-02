{
  pkgs,
}:

let
  version = "26.12";
  src = pkgs.fetchFromGitHub {
    owner = "niri-wm";
    repo = "niri";
    tag = "v${version}";
    hash = "sha256-wEZbbqNJKD1faBXwjys5UPa6My0rahSmk6VC/nAy2A0=";
  };
  cargoHash = "sha256-GlP/o9r1b2xsgH7Op26+zRV5KLZIFfyKJ64Tbe/GRT0=";
in
pkgs.niri.overrideAttrs (oldAttrs: {
  inherit version src cargoHash;
  # Older nixpkgs `buildRustPackage` computes `cargoDeps` from `cargoHash`
  # before `overrideAttrs` runs, so override it explicitly as well.
  cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
    pname = "niri";
    inherit version src;
    hash = cargoHash;
  };
  patches = (oldAttrs.patches or [ ]) ++ [
    # https://github.com/niri-wm/niri/pull/3771
    ../niri-patched/3771.diff
    # Queue a redraw after overview_gesture_end() switches from gesture to
    # animation, so a touchscreen edge swipe can't leave overview stuck.
    ./overview-gesture-redraw.diff
  ];
})
