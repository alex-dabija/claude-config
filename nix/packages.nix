{ inputs, ... }:
{
  perSystem = { pkgs, ... }: {
    packages.default = pkgs.runCommand "claude-config" {} ''
      mkdir -p $out
      cp -r ${inputs.self}/skills $out/
      cp -r ${inputs.self}/commands $out/
    '';
  };
}
