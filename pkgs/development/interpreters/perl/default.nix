{ callPackage }:

let
  # Common passthru for all perl interpreters.
  # copied from lua
  passthruFun =
    {
      overrides,
      perlOnBuildForBuild,
      perlOnBuildForHost,
      perlOnBuildForTarget,
      perlOnHostForHost,
      perlOnTargetForTarget,
      perlAttr ? null,
      tests ? { },
      self, # is perlOnHostForTarget
    }:
    let
      perlPackages =
        callPackage
        # Function that when called
        # - imports perl-packages.nix
        # - adds spliced package sets to the package set
          (
            {
              stdenv,
              pkgs,
              perl,
              lib,
              callPackage,
              makeScopeWithSplicing',
            }:
            let
              perlPackagesFun = callPackage ../../../top-level/perl-packages.nix {
                inherit stdenv pkgs;
                perl = self;
              };

              # Security overrides for CPAN distributions whose fixed release
              # is not part of this release series.  Applied with lib.extends
              # so that every consumer inside the package set (e.g. HTTP-Date's
              # propagatedBuildInputs) picks up the patched module.
              perlSecurityOverrides = final: prev: {
                TimeDate = prev.TimeDate.overrideAttrs (oldAttrs: {
                  patches =
                    (oldAttrs.patches or [ ])
                    ++ (import ../../../development/perl-modules/TimeDate-security-patches.nix);
                });
              };

              otherSplices = {
                selfBuildBuild = perlOnBuildForBuild.pkgs;
                selfBuildHost = perlOnBuildForHost.pkgs;
                selfBuildTarget = perlOnBuildForTarget.pkgs;
                selfHostHost = perlOnHostForHost.pkgs;
                selfTargetTarget = perlOnTargetForTarget.pkgs or { };
              };
            in
            makeScopeWithSplicing' {
              inherit otherSplices;
              f = lib.extends perlSecurityOverrides perlPackagesFun;
            }
          )
          {
            perl = self;
          };
    in
    rec {
      buildEnv = callPackage ./wrapper.nix {
        perl = self;
        inherit (pkgs) requiredPerlModules;
      };
      withPackages = f: buildEnv.override { extraLibs = f pkgs; };
      pkgs = perlPackages // (overrides pkgs);
      interpreter = "${self}/bin/perl";
      libPrefix = "lib/perl5/site_perl";
      perlOnBuild = perlOnBuildForHost.override {
        inherit overrides;
        self = perlOnBuild;
      };

      inherit tests;
    };

in
rec {
  perl5 = callPackage ./interpreter.nix {
    self = perl5;
    version = "5.42.3";
    sha256 = "sha256-ETd0CYWDe1zfFfDPq5Miedy0NS+RL+1vwUTotPCCNic=";
    inherit passthruFun;
  };
}
