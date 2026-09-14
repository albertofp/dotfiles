{
  pkgs,
  zen-browser-pkg ? null,
  ...
}:

{
  home.packages =
    with pkgs;
    [
      # Editors / viewers
      neovim
      glow
      fastfetch
      lazygit

      # File utils
      eza
      bat
      tree
      wget
      ripgrep
      jq
      yq
      btop
      cloc

      # Dev
      go
      nodejs
      deno
      shellcheck
      tree-sitter
      golangci-lint
      kubectl
      kubectx
      k9s
      kustomize
      gum
      hyperfine
      pyenv

      # Media / screen tools
      ffmpeg
      mpv
      silicon

      # Network
      nmap

      # Nix linting / formatting
      statix
      deadnix
      nixfmt

      # Secrets
      age

      # CI / workflow linting
      actionlint

      # Rust toolchain — pinned stable via rust-overlay
      rust-bin.stable.latest.default

      # AWS / cloud
      awscli2

      # GitHub CLI
      gh

      # direnv — per-directory environment variables
      direnv

      # OpenCode AI coding agent
      opencode

      # Fonts
      nerd-fonts.jetbrains-mono

      # Misc
      anki
    ]
    ++ pkgs.lib.optionals pkgs.stdenv.isLinux (
      [
        # Linux GUI / system
        piper
        ghostty
        runelite
        vlc
        wl-clipboard
        wlsunset
        jellyfin-desktop

        # Hyprland user-space tools
        wofi
        sddm-astronaut
        networkmanagerapplet
        brightnessctl
        playerctl
      ]
      ++ (if zen-browser-pkg != null then [ zen-browser-pkg ] else [ ])
    )
    ;
}
