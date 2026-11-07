{
  config,
  lib,
  pkgs,
  ...
}:
let
  fish = {
    name = "fish";
    sessionExtension = "fish";
  };
  zsh = {
    name = "zsh";
    sessionExtension = "sh";
  };

  reload = shell: ''
    builtin source ${lib.escapeShellArg "${config.xdg.configHome}/shell/environment.${shell.sessionExtension}"}
    builtin source ${lib.escapeShellArg "${config.xdg.configHome}/${shell.name}/aliases.${shell.name}"}
    ${lib.optionalString (shell.name == "zsh") "rehash"}
  '';
in
{
  xdg.configFile = {
    "fish/functions/reload-home-manager.fish".source =
      pkgs.runCommandLocal "reload-home-manager.fish"
        {
          nativeBuildInputs = [ pkgs.buildPackages.babelfish ];
          script = pkgs.writeText "reload-home-manager.sh" ''
            reload-home-manager() {
              ${reload fish}
            }
          '';
        }
        ''
          babelfish < "$script" > "$out"
        '';

    "zsh/functions/reload-home-manager".text = reload zsh + "rehash\n";
  };
}
