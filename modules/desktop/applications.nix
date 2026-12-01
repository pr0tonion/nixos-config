{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # Core / requested
    git
    lazygit
    neovim
    google-chrome
    discord
    ghostty
    android-studio
    android-tools # adb/fastboot; replaces the removed programs.adb module
    python313
    uv # Python package/venv/version manager (replaces pip + venv + pyenv)
    nodejs_22 # Expo SDK 54 requires Node >= 20.19.4 / 22.12 — pin to 22
    yarn
    # eas-cli: install per-project (`yarn add -D eas-cli`) — nixpkgs ships an
    # unbuilt copy (no build/, no oclif.manifest.json) so only `help` works.
    watchman # Metro file-watcher; without it bundling/hot-reload is slow
    jdk17 # React Native 0.81 / AGP 8.x mandates JDK 17 for Gradle
    gcc # node-gyp needs a C/C++ compiler for native modules
    gnumake # ditto (react-native-nitro-modules builds native code)
    pkg-config # ditto
    # From unstable: 26.05's vscode 1.144 patchPhase still rm's the old @vscode/ripgrep path and fails
    pkgs-unstable.vscode-fhs

    # Plasma tiling window manager (enable in System Settings -> KWin Scripts)
    kdePackages.krohnkite

    # General desktop
    firefox
    mpv
    obs-studio
    bitwarden-desktop
    signal-desktop
    libreoffice-fresh
    gimp
    spotify
    thunderbird

    # AI tooling — pulled from unstable for the latest version
    pkgs-unstable.claude-code

    # Gaming overlay — shows FPS, frametimes, GPU/CPU load in-game
    mangohud

    # Gaming platform for non-Steam games (Wine, emulators, etc.)
    lutris

    # WoW addon manager with CurseForge support
    pkgs-unstable.wowup-cf

    # Docker CLI and Compose plugin
    docker-compose

    # AWS CLI
    awscli2

    # SQL TUI client
    lazysql
  ];

  # Steam (Proton is downloaded through Steam itself, no separate package needed)
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    gamescopeSession.enable = true;
    # Proton-GE: better game compatibility and performance than stock Proton for many titles
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  hardware.steam-hardware.enable = true;

  # CPU governor + niceness boost for games that opt in
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
      };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
        amd_performance_level = "high";
      };
    };
  };

  # Docker daemon — admin is added to the docker group in modules/desktop/users.nix
  virtualisation.docker.enable = true;

  # Android Studio USB debugging. programs.adb was removed in 26.05 — systemd 258
  # applies the USB uaccess rules itself, so only the adb binary is needed and
  # android-tools provides it (see environment.systemPackages above).

  # Allow Mason (Neovim) and other prebuilt generic-Linux binaries to run on NixOS.
  # Without this, dynamically linked executables fail with "Could not start ...".
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++ — required by lua-language-server and most native LSPs
      zlib
      openssl
      icu
      libgcc
      # Android SDK prebuilt binaries (aapt2, sdkmanager, emulator) are linked
      # against generic glibc paths and these shared libs:
      ncurses5 # libtinfo.so.5 for older aapt
      bzip2 # sdkmanager extracts SDK packages
      libxcrypt-legacy # libcrypt.so.1 for sdkmanager (split out of glibc)
      libGL # emulator + layout previews
    ];
  };

  # React Native / Android dev environment.
  # ANDROID_HOME: read by Gradle and Expo CLI to locate the SDK.
  # ANDROID_SDK_ROOT: legacy variable, still read by sdkmanager and some Gradle plugins.
  # JAVA_HOME: Gradle daemon picks this up; without it Gradle may use the wrong JDK major version.
  # PATH additions expose adb/emulator/sdkmanager/avdmanager to the shell.
  environment.sessionVariables = {
    ANDROID_HOME = "$HOME/Android/Sdk";
    ANDROID_SDK_ROOT = "$HOME/Android/Sdk";
    JAVA_HOME = "${pkgs.jdk17.home}";
  };
  environment.extraInit = ''
    export PATH="$PATH:$HOME/Android/Sdk/platform-tools:$HOME/Android/Sdk/cmdline-tools/latest/bin:$HOME/Android/Sdk/emulator"
  '';
}
