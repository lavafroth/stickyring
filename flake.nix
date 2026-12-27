{
  description = "flake for github:lavafroth/stickyring";

  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {

        default =
          let
            cflags = "-s -O2 -Wall -Wextra -Wformat=2 -Wshadow -Wconversion";
            version = "0.1.0";
          in
          pkgs.stdenv.mkDerivation {
            name = "stickyring";
            inherit version;
            inherit cflags;

            doCheck = true;

            src = ./.;
            buildInputs = [ pkgs.liburing ];

            buildPhase = ''
              $CC ./src/main.c -o stickyring -luring $cflags
            '';

            checkPhase = ''
              $CC ./tests/tests.c -o testrunner $cflags
              ./testrunner
            '';

            installPhase = ''
              mkdir -p $out/bin
              mv stickyring $out/bin/stickyring
            '';
          };
      });

      nixosModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.services.stickyring;
        in
        {
          options.services.stickyring = {
            enable = lib.mkEnableOption "Stickyring sticky keys service";

            timeout = lib.mkOption {
              type = lib.types.int;
              description = "lock a key if pressed twice within this time window";
              default = 300;
            };

            touchpad = {
              enable = lib.mkOption {
                type = lib.types.bool;
                description = "enable touchpad support";
                default = true;
              };

              grace = lib.mkOption {
                type = lib.types.int;
                description = "radius in millimeters of a circle within which a small drag is considered a tap";
                default = 5;
              };

              timeout = lib.mkOption {
                type = lib.types.int;
                description = "duration for which latched keys stay active";
                default = 400;
              };
            };

            leftshift = lib.mkOption {
              type = lib.types.bool;
              description = "sticky left shift key";
              default = true;
            };

            rightshift = lib.mkOption {
              type = lib.types.bool;
              description = "sticky right shift key";
              default = false;
            };

            leftctrl = lib.mkOption {
              type = lib.types.bool;
              description = "sticky left control key";
              default = true;
            };

            rightctrl = lib.mkOption {
              type = lib.types.bool;
              description = "sticky right control key";
              default = true;
            };

            leftmeta = lib.mkOption {
              type = lib.types.bool;
              description = "sticky left meta key";
              default = true;
            };

            rightmeta = lib.mkOption {
              type = lib.types.bool;
              description = "sticky right meta key";
              default = false;
            };

            leftalt = lib.mkOption {
              type = lib.types.bool;
              description = "sticky left alt key";
              default = true;
            };

            rightalt = lib.mkOption {
              type = lib.types.bool;
              description = "sticky right alt key";
              default = true;
            };
          };

          config = lib.mkIf cfg.enable {

            systemd.services.stickyring = {
              description = "stickyring sticky keys service";
              wantedBy = [ "multi-user.target" ];
              serviceConfig = {

                # ExecStart = "${self.packages.${pkgs.system}.default}/bin/stickyring";
                ExecStart = "${self.packages.${pkgs.system}.default}/bin/stickyring ${
                  let
                    configContents = lib.generators.toINIWithGlobalSection { } {
                      globalSection = {
                        timeout = cfg.timeout;
                        leftshift = cfg.leftshift;
                        rightshift = cfg.rightshift;
                        leftctrl = cfg.leftctrl;
                        rightctrl = cfg.rightctrl;
                        leftmeta = cfg.leftmeta;
                        rightmeta = cfg.rightmeta;
                        leftalt = cfg.leftalt;
                        rightalt = cfg.rightalt;
                      };
                      sections = lib.optionalAttrs cfg.touchpad.enable {
                        touchpad = removeAttrs cfg.touchpad [ "enable" ];
                      };
                    };
                  in
                  pkgs.writeText "config.ini" configContents
                }";

                Type = "exec";
              };
            };
          };
        };

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          buildInputs = with pkgs; [
            stdenv.cc.cc.lib
            clang-tools
            liburing
            clang
            llvmPackages.lldb
          ];
        };

      });

    };
}
