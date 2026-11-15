{
  description = "volei — app Flutter de vôlei";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = { allowUnfree = true; android_sdk.accept_license = true; };
      };
      android = pkgs.androidenv.composeAndroidPackages {
        platformVersions = [ "35" "36" ];
        buildToolsVersions = [ "35.0.0" ];
        includeNDK = true;
        includeEmulator = false;
      };
    in {
      # Toolchain leve usada pelo gate (`just toolchain` cria o symlink .toolchain)
      packages.${system}.flutter = pkgs.flutter;

      devShells.${system} = {
        # analyze/test — sem Android SDK
        default = pkgs.mkShell { packages = [ pkgs.flutter pkgs.just ]; };
        # build de APK / rodar no celular
        android = pkgs.mkShell {
          packages = [ pkgs.flutter pkgs.just pkgs.jdk17 android.androidsdk ];
          ANDROID_HOME = "${android.androidsdk}/libexec/android-sdk";
          ANDROID_SDK_ROOT = "${android.androidsdk}/libexec/android-sdk";
          JAVA_HOME = pkgs.jdk17.home;
        };
      };
    };
}
