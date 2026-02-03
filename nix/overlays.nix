{ inputs, ... }:
{
  flake.overlays.default = final: prev: {
    claude-config = final.runCommand "claude-config" {} ''
      mkdir -p $out
      cp -r ${inputs.self}/skills $out/
      cp -r ${inputs.self}/commands $out/
    '';
  };
}
