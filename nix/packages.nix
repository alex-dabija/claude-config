{inputs, ...}: {
  perSystem = {pkgs, ...}: let
    scan-codebase = let
      python = pkgs.python3.withPackages (ps: [ps.tiktoken]);
    in
      pkgs.runCommandLocal "scan-codebase" {} ''
        mkdir -p $out/bin
        echo '#!${python}/bin/python3' > $out/bin/scan-codebase
        tail -n +3 ${inputs.self}/skills/cartographer/scripts/scan-codebase.py >> $out/bin/scan-codebase
        chmod +x $out/bin/scan-codebase
      '';

    spec-filename = pkgs.runCommandLocal "spec-filename" {} ''
      mkdir -p $out/bin
      echo '#!${pkgs.nushell}/bin/nu' > $out/bin/spec-filename
      tail -n +2 ${inputs.self}/commands/scripts/spec-filename.nu >> $out/bin/spec-filename
      chmod +x $out/bin/spec-filename
    '';
  in {
    packages = {
      inherit scan-codebase spec-filename;

      default = pkgs.runCommand "claude-config" {} ''
        mkdir -p $out
        cp -r ${inputs.self}/skills $out/
        cp -r ${inputs.self}/commands $out/
        chmod -R u+w $out

        substituteInPlace $out/skills/cartographer/SKILL.md \
          --subst-var-by scan-codebase '${scan-codebase}'

        substituteInPlace $out/commands/interview.md \
          --subst-var-by spec-filename '${spec-filename}'
      '';
    };
  };
}
