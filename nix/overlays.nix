{inputs, ...}: {
  flake.overlays.default = final: prev: {
    scan-codebase = let
      python = final.python3.withPackages (ps: [ps.tiktoken]);
    in
      final.runCommandLocal "scan-codebase" {} ''
        mkdir -p $out/bin
        echo '#!${python}/bin/python3' > $out/bin/scan-codebase
        tail -n +3 ${inputs.self}/skills/cartographer/scripts/scan-codebase.py >> $out/bin/scan-codebase
        chmod +x $out/bin/scan-codebase
      '';

    spec-filename = final.runCommandLocal "spec-filename" {} ''
      mkdir -p $out/bin
      echo '#!${final.nushell}/bin/nu' > $out/bin/spec-filename
      tail -n +2 ${inputs.self}/commands/scripts/spec-filename.nu >> $out/bin/spec-filename
      chmod +x $out/bin/spec-filename
    '';

    claude-config = final.runCommand "claude-config" {} ''
      mkdir -p $out
      cp -r ${inputs.self}/skills $out/
      cp -r ${inputs.self}/commands $out/
      chmod -R u+w $out

      substituteInPlace $out/skills/cartographer/SKILL.md \
        --subst-var-by scan-codebase '${final.scan-codebase}'

      substituteInPlace $out/commands/interview.md \
        --subst-var-by spec-filename '${final.spec-filename}'
    '';
  };
}
