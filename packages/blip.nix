{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  sqlite,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "blip";
  version = "0.8.2-rc.1";

  src = fetchFromGitHub {
    owner = "picogeeks";
    repo = "blip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+y4dAtUZGMN3LWrsTwXNLarGL4spp7Emv82uSvenz08=";
  };

  cargoHash = "sha256-2aEYZvW3QIrr1SFEHKe6/AxLYzYaqHq6HrxWgjxpC7M=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [sqlite];

  # cli_tests runs `blip --install-desktop`, which writes under $HOME
  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  postInstall = ''
    installManPage man/blip.1
  '';

  meta = {
    description = "Lightweight internet speed test TUI and CLI";
    homepage = "https://github.com/picogeeks/blip";
    changelog = "https://github.com/picogeeks/blip/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "blip";
    platforms = lib.platforms.unix;
  };
})
