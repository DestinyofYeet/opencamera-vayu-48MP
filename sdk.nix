let
  pkgs = import <nixpkgs> { config = { android_sdk.accept_license = true; allowUnfree = true; }; };
  android = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [ "37.0" ];
    buildToolsVersions = [ "37.0.0" "36.0.0" ];
    includeEmulator = false; includeSystemImages = false; includeNDK = false;
  };
in pkgs.mkShell {
  buildInputs = [ android.androidsdk pkgs.jdk17 ];
  ANDROID_HOME = "${android.androidsdk}/libexec/android-sdk";
  ANDROID_SDK_ROOT = "${android.androidsdk}/libexec/android-sdk";
  JAVA_HOME = "${pkgs.jdk17}";
}
