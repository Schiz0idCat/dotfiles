{
  requires = [ "secret-service" ];

  build =
    {
      pkgs,
      inputs,
      config,
    }:
    let
      package = inputs.spotifast.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    if config.my.buildProfile == "low-memory" then
      package.overrideAttrs (_: {
        # Upstream CI covers the tests; this build profile avoids exhausting
        # RAM on low-memory hosts.
        doCheck = false;
        CARGO_BUILD_JOBS = "2";
      })
    else
      package;
}
