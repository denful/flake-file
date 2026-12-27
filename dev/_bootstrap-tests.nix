{
  pkgs ? import <nixpkgs> { },
  outdir ? ".",
  ...
}@args:
let

  bootstrap =
    modules:
    import ./.. (
      args
      // {
        inherit modules;
      }
    );

  empty = bootstrap {
    inputs.empty.url = "github:denful/empty-flake";
    outputs = _: { };
  };

  tack-test = bootstrap {
    inputs.empty.url = "github:denful/empty-flake";
    outputs = _: { };
  };

  lon-subdir = bootstrap {
    inputs.empty.url = "github:denful/empty-flake";
    flake-file.lon.lockDir = "lon";
    outputs = _: { };
  };

  formatter-home = bootstrap {
    flake-file.formatter =
      pkgs:
      pkgs.writeShellScriptBin "test-formatter" ''
        set -eu
        test -f "$1"
        mkdir -p "$HOME/.cache/formatter"
        echo "# formatted" >> "$1"
      '';
    outputs = _: { };
  };

  all-inputs-schemes = bootstrap {
    inputs.simple.url = "github:denful/empty-flake";
    inputs.withBranch.url = "github:denful/empty-flake/main";
    inputs.noflake = {
      url = "github:denful/empty-flake/main";
      flake = false;
    };
    inputs.gitHttps.url = "git+https://github.com/denful/empty-flake";
    inputs.tarball.url = "https://github.com/denful/empty-flake/archive/main.tar.gz";
    inputs.tarballPlus.url = "tarball+https://github.com/denful/empty-flake/archive/main.tar.gz";
    inputs.fileHttps.url = "file+https://github.com/denful/empty-flake/archive/main.tar.gz";
    inputs.attrGh = {
      type = "github";
      owner = "denful";
      repo = "empty-flake";
    };
    inputs.attrGhRef = {
      type = "github";
      owner = "denful";
      repo = "empty-flake";
      ref = "main";
    };
    inputs.followsSimple.follows = "simple";
  };

  dotted-name = bootstrap {
    inputs."nixpkgs-25.05".url = "github:denful/empty-flake";
    outputs = _: { };
  };

  pin-empty = bootstrap {
    inputs.foo.url = "github:denful/empty-flake";
    outputs = _: { };
  };

  pin-moved = bootstrap {
    inputs.foo.url = "github:vic/import-tree";
    outputs = _: { };
  };

  pin-untracked = bootstrap {
    inputs.foo.url = "github:denful/empty-flake";
    flake-file.trackPinUrls = false;
    outputs = _: { };
  };

  pin-untracked-moved = bootstrap {
    inputs.foo.url = "github:vic/import-tree";
    flake-file.trackPinUrls = false;
    outputs = _: { };
  };

  pin-missing = bootstrap {
    inputs.empty.url = "github:denful/empty-flake";
    inputs.missing.url = "github:denful/no-such-repo-for-flake-file-tests";
    outputs = _: { };
  };

  pin-attrs = bootstrap {
    inputs.queryRef.url = "github:denful/empty-flake?ref=main";
    inputs.attrRev = {
      type = "github";
      owner = "denful";
      repo = "empty-flake";
      rev = "a402c2c33ff3f5010eb0357d8228f27fb7083cbd";
    };
    inputs.gitRev.url = "git+https://github.com/denful/empty-flake?ref=main&rev=a402c2c33ff3f5010eb0357d8228f27fb7083cbd";
    outputs = _: { };
  };

  pin-dir = bootstrap {
    inputs.empty.url = "github:denful/empty-flake";
    inputs.subdir.url = "github:denful/empty-flake?dir=sub";
    outputs = _: { };
  };

  pin-host = bootstrap {
    inputs.enterprise = {
      type = "github";
      host = "github.example.org";
      owner = "denful";
      repo = "empty-flake";
    };
    outputs = _: { };
  };

  flake-parts = bootstrap {
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
  };

  bootstrap-all = import ./.. (
    args
    // {
      bootstrap = true;
      modules = {
        outputs = _: { };
      };
    }
  );

  bootstrap-selected = import ./.. (
    args
    // {
      bootstrap = [
        "flake-file"
        "nixpkgs"
      ];
      modules = {
        outputs = _: { };
      };
    }
  );

  bootstrap-override = import ./.. (
    args
    // {
      bootstrap = true;
      modules = {
        inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        outputs = _: { };
      };
    }
  );

  flake-parts-follows = bootstrap {
    inputs.nixpkgs-lib.url = "github:denful/empty-flake";
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
    inputs.flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs-lib";
  };

  # horyzon7's shape: flake-parts' nixpkgs-lib follows nixpkgs, and with-inputs gets only the
  # written follows file. nixpkgs is nixpkgs.lib so flake-parts' outputs can evaluate.
  flake-parts-with-inputs = bootstrap {
    inputs.nixpkgs.url = "github:nix-community/nixpkgs.lib";
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
    inputs.flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    inputs.with-inputs = {
      url = "github:denful/with-inputs";
      flake = false;
    };
    outputs = _: { };
  };

  flake-parts-follows-other = bootstrap {
    inputs.nixpkgs.url = "github:denful/empty-flake";
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
    inputs.flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  };

  flake-parts-skip = bootstrap {
    inputs.flake-parts.url = "github:hercules-ci/flake-parts";
    inputs.flake-parts.inputs.nixpkgs-lib.follows = "";
  };

  parts-builder =
    meta:
    bootstrap {
      imports = [ (import ./../modules/flake-parts-builder (pkgs.writeTextDir "_meta/cache.nix" meta)) ];
      outputs = _: { };
    };

  parts-builder-cache = parts-builder ''
    {
      extraSubstituters = [ "https://example.cachix.org" ];
      extraTrustedPublicKeys = [ "example.cachix.org-1:AAAA" ];
    }
  '';

  parts-builder-empty = parts-builder ''
    {
      extraSubstituters = [ ];
      extraTrustedPublicKeys = [ ];
    }
  '';

  test-inputs = pkgs.writeShellApplication {
    name = "test-inputs";
    runtimeInputs = [
      (empty.flake-file.apps.write-inputs pkgs)
    ];
    text = ''
      write-inputs
      cat ${outdir}/inputs.nix
      grep github:denful/empty-flake ${outdir}/inputs.nix
    '';
  };

  test-flake = pkgs.writeShellApplication {
    name = "test-flake";
    runtimeInputs = [
      pkgs.nix
      (empty.flake-file.apps.write-flake pkgs)
    ];
    text = ''
      write-flake
      cat ${outdir}/flake.nix
      grep github:denful/empty-flake ${outdir}/flake.nix
    '';
  };

  test-flake-formatter-home = pkgs.writeShellApplication {
    name = "test-flake-formatter-home";
    runtimeInputs = [ (formatter-home.flake-file.apps.write-flake pkgs) ];
    text = ''
      write-flake
      grep -Fx '# formatted' ${outdir}/flake.nix
    '';
  };

  test-flake-quoted-name = pkgs.writeShellApplication {
    name = "test-flake-quoted-name";
    runtimeInputs = [
      pkgs.nix
      (dotted-name.flake-file.apps.write-flake pkgs)
    ];
    text = ''
      write-flake
      cat ${outdir}/flake.nix
      nix-instantiate --parse ${outdir}/flake.nix > /dev/null
      grep -F '"nixpkgs-25.05".url' ${outdir}/flake.nix
    '';
  };
  test-flake-parts-builder-nixconfig = pkgs.writeShellApplication {
    name = "test-flake-parts-builder-nixconfig";
    runtimeInputs = [ pkgs.gnugrep ];
    text = ''
      ${pkgs.lib.getExe (parts-builder-cache.flake-file.apps.write-flake pkgs)}
      cat ${outdir}/flake.nix
      grep -F 'extra-substituters = [ "https://example.cachix.org" ];' ${outdir}/flake.nix
      grep -F 'extra-trusted-public-keys = [ "example.cachix.org-1:AAAA" ];' ${outdir}/flake.nix
      ${pkgs.lib.getExe (parts-builder-empty.flake-file.apps.write-flake pkgs)}
      cat ${outdir}/flake.nix
      if grep -iE 'substituters|public-?keys' ${outdir}/flake.nix; then exit 1; fi
    '';
  };

  test-flake-stale-lock-flake-attr = pkgs.writeShellApplication {
    name = "test-flake-stale-lock-flake-attr";
    runtimeInputs = [
      pkgs.gnugrep
      (empty.flake-file.apps.write-flake pkgs)
    ];
    text = ''
      lock() {
        printf '{"nodes":{"root":{"inputs":{"empty":"empty"}},"empty":{"locked":{"type":"github"}%s}},"root":"root","version":7}' "$1" > ${outdir}/flake.lock
      }
      lock ',"flake":false'
      write-flake 2> ${outdir}/stale.err
      grep -F 'nix flake update empty' ${outdir}/stale.err
      lock ""
      write-flake 2> ${outdir}/fresh.err
      if grep -F 'flake-file:' ${outdir}/fresh.err; then exit 1; fi
    '';
  };

  test-bootstrap-all-inputs = pkgs.writeShellApplication {
    name = "test-bootstrap-all-inputs";
    runtimeInputs = [
      (bootstrap-all.flake-file.apps.write-inputs pkgs)
    ];
    text = ''
      write-inputs
      grep github:denful/import-tree ${outdir}/inputs.nix
      grep github:denful/flake-file ${outdir}/inputs.nix
      grep github:hercules-ci/flake-parts ${outdir}/inputs.nix
      grep channels.nixos.org/nixpkgs-unstable ${outdir}/inputs.nix
    '';
  };

  test-bootstrap-selected-inputs = pkgs.writeShellApplication {
    name = "test-bootstrap-selected-inputs";
    runtimeInputs = [
      (bootstrap-selected.flake-file.apps.write-inputs pkgs)
    ];
    text = ''
      write-inputs
      grep github:denful/flake-file ${outdir}/inputs.nix
      grep channels.nixos.org/nixpkgs-unstable ${outdir}/inputs.nix
      if grep github:denful/import-tree ${outdir}/inputs.nix; then
        exit 1
      fi
      if grep github:hercules-ci/flake-parts ${outdir}/inputs.nix; then
        exit 1
      fi
    '';
  };

  test-bootstrap-input-override = pkgs.writeShellApplication {
    name = "test-bootstrap-input-override";
    runtimeInputs = [
      (bootstrap-override.flake-file.apps.write-inputs pkgs)
    ];
    text = ''
      write-inputs
      grep github:nixos/nixpkgs/nixos-unstable ${outdir}/inputs.nix
    '';
  };

  test-flake-public = pkgs.writeShellApplication {
    name = "test-flake-public";
    runtimeInputs = [
      pkgs.nix
    ];
    text = ''
      nix-shell -E '
        let
          pkgs = import <nixpkgs> { };
          ff = import ${./..} {
            inherit pkgs;
            outdir = "${outdir}";
            modules = {
              inputs.empty.url = "github:denful/empty-flake";
              outputs = _: { };
            };
          };
        in
        ff.write-flake
      ' --run write-flake
      cat ${outdir}/flake.nix
      grep github:denful/empty-flake ${outdir}/flake.nix
    '';
  };

  test-flake-public-ignores-broken-app = pkgs.writeShellApplication {
    name = "test-flake-public-ignores-broken-app";
    runtimeInputs = [
      pkgs.nix
    ];
    text = ''
      nix-shell -E '
        let
          pkgs = import <nixpkgs> { };
          ff = import ${./..} {
            inherit pkgs;
            outdir = "${outdir}";
            modules = {
              inputs.empty.url = "github:denful/empty-flake";
              outputs = _: { };
              flake-file.apps.write-broken =
                pkgs:
                pkgs.runCommand "write-broken" { } "exit 1";
            };
          };
        in
        ff.write-flake
      ' --run write-flake
      cat ${outdir}/flake.nix
      grep github:denful/empty-flake ${outdir}/flake.nix
    '';
  };

  test-npins = pkgs.writeShellApplication {
    name = "test-npins";
    runtimeInputs = [
      (empty.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins | has("empty")' ${outdir}/npins/sources.json
    '';
  };

  test-npins-transitive = pkgs.writeShellApplication {
    name = "test-npins-transitive";
    runtimeInputs = [
      (flake-parts.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins."flake-parts".url | contains("hercules-ci/flake-parts")' ${outdir}/npins/sources.json
      jq -e '.pins."nixpkgs-lib".url | contains("nix-community/nixpkgs.lib")' ${outdir}/npins/sources.json
    '';
  };

  test-npins-follows = pkgs.writeShellApplication {
    name = "test-npins-follows";
    runtimeInputs = [
      (flake-parts-follows.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins."flake-parts".url | contains("hercules-ci/flake-parts")' ${outdir}/npins/sources.json
      jq -e '.pins."nixpkgs-lib".url | contains("denful/empty")' ${outdir}/npins/sources.json
    '';
  };

  test-npins-follows-with-inputs = pkgs.writeShellApplication {
    name = "test-npins-follows-with-inputs";
    runtimeInputs = [
      pkgs.nix
      (flake-parts-with-inputs.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      jq -e '.pins | has("nixpkgs-lib") | not' ${outdir}/npins/sources.json
      nix-instantiate --eval --strict --expr '
        let
          sources = import ${outdir}/npins;
          with-inputs = import sources.with-inputs;
        in
        (with-inputs sources [ ${outdir}/npins/follows.nix ] (inputs: { ok = inputs.flake-parts.lib ? mkFlake; })).ok'
    '';
  };

  test-npins-follows-other = pkgs.writeShellApplication {
    name = "test-npins-follows-other";
    runtimeInputs = [
      pkgs.nix
      (flake-parts-follows-other.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins."flake-parts".url | contains("hercules-ci/flake-parts")' ${outdir}/npins/sources.json
      jq -e '.pins."nixpkgs".url | contains("denful/empty")' ${outdir}/npins/sources.json
      jq -e '.pins | has("nixpkgs-lib") | not' ${outdir}/npins/sources.json
      [ "$(nix-instantiate --eval --strict --json ${outdir}/npins/follows.nix)" = '{"flake-parts":{"inputs":{"nixpkgs-lib":{"follows":"nixpkgs"}}}}' ]
    '';
  };

  test-lon = pkgs.writeShellApplication {
    name = "test-lon";
    runtimeInputs = [
      (empty.flake-file.apps.write-lon pkgs)
      pkgs.jq
    ];
    text = ''
      write-lon
      cat ${outdir}/lon.lock
      jq -e '.sources | has("empty")' ${outdir}/lon.lock
      [ -e ${outdir}/lon.nix ]
    '';
  };

  test-lon-lock-dir = pkgs.writeShellApplication {
    name = "test-lon-lock-dir";
    runtimeInputs = [
      (lon-subdir.flake-file.apps.write-lock pkgs)
      pkgs.jq
      pkgs.lon
    ];
    text = ''
      mkdir -p ${outdir}/lon
      (cd ${outdir}/lon && lon init)
      write-lock
      cat ${outdir}/lon/lon.lock
      jq -e '.sources | has("empty")' ${outdir}/lon/lon.lock
      [ -e ${outdir}/lon/lon.nix ]
      [ -e ${outdir}/lon/lon-follows.nix ]
      [ -e ${outdir}/lon/lon-flake-file-urls.tsv ]
      [ ! -e ${outdir}/lon.lock ]
    '';
  };

  test-lon-follows-other = pkgs.writeShellApplication {
    name = "test-lon-follows-other";
    runtimeInputs = [
      pkgs.nix
      (flake-parts-follows-other.flake-file.apps.write-lon pkgs)
      pkgs.jq
    ];
    text = ''
      write-lon
      cat ${outdir}/lon.lock
      jq -e '.sources."flake-parts".owner == "hercules-ci"' ${outdir}/lon.lock
      jq -e '.sources.nixpkgs.repo | contains("empty")' ${outdir}/lon.lock
      jq -e '.sources | has("nixpkgs-lib") | not' ${outdir}/lon.lock
      [ "$(nix-instantiate --eval --strict --json ${outdir}/lon-follows.nix)" = '{"flake-parts":{"inputs":{"nixpkgs-lib":{"follows":"nixpkgs"}}}}' ]
    '';
  };

  test-niv = pkgs.writeShellApplication {
    name = "test-niv";
    runtimeInputs = [
      (empty.flake-file.apps.write-niv pkgs)
      pkgs.jq
    ];
    text = ''
      write-niv
      cat ${outdir}/nix/sources.json
      jq -e 'has("empty")' ${outdir}/nix/sources.json
      jq -e 'has("nixpkgs") | not' ${outdir}/nix/sources.json
      [ -e ${outdir}/nix/sources.nix ]
    '';
  };

  test-niv-follows-other = pkgs.writeShellApplication {
    name = "test-niv-follows-other";
    runtimeInputs = [
      pkgs.nix
      (flake-parts-follows-other.flake-file.apps.write-niv pkgs)
      pkgs.jq
    ];
    text = ''
      write-niv
      cat ${outdir}/nix/sources.json
      jq -e '."flake-parts".owner == "hercules-ci"' ${outdir}/nix/sources.json
      jq -e '.nixpkgs.repo | contains("empty")' ${outdir}/nix/sources.json
      jq -e 'has("nixpkgs-lib") | not' ${outdir}/nix/sources.json
      [ "$(nix-instantiate --eval --strict --json ${outdir}/nix/follows.nix)" = '{"flake-parts":{"inputs":{"nixpkgs-lib":{"follows":"nixpkgs"}}}}' ]
    '';
  };

  test-npins-skip = pkgs.writeShellApplication {
    name = "test-npins-skip";
    runtimeInputs = [
      (flake-parts-skip.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins."flake-parts".url | contains("hercules-ci/flake-parts")' ${outdir}/npins/sources.json
      jq -e '.pins | has("nixpkgs-lib") | not' ${outdir}/npins/sources.json
    '';
  };

  test-npins-schemes = pkgs.writeShellApplication {
    name = "test-npins-schemes";
    runtimeInputs = [
      (all-inputs-schemes.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins | has("simple")'      ${outdir}/npins/sources.json
      jq -e '.pins | has("withBranch")'  ${outdir}/npins/sources.json
      jq -e '.pins | has("noflake")'     ${outdir}/npins/sources.json
      jq -e '.pins | has("gitHttps")'    ${outdir}/npins/sources.json
      jq -e '.pins | has("tarball")'     ${outdir}/npins/sources.json
      jq -e '.pins | has("tarballPlus")' ${outdir}/npins/sources.json
      jq -e '.pins | has("fileHttps")'   ${outdir}/npins/sources.json
      jq -e '.pins | has("attrGh")'      ${outdir}/npins/sources.json
      jq -e '.pins | has("attrGhRef")'   ${outdir}/npins/sources.json
      jq -e '.pins | has("followsSimple") | not' ${outdir}/npins/sources.json
    '';
  };

  # With trackPinUrls = false no sidecar is written and an existing pin is never re-added.
  test-npins-untracked = pkgs.writeShellApplication {
    name = "test-npins-untracked";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      lock=${outdir}/npins/sources.json
      ${pin-untracked.flake-file.apps.write-npins pkgs}/bin/write-npins
      jq -e '.pins.foo.repository.repo == "empty-flake"' "$lock"
      test ! -e ${outdir}/npins/flake-file-urls.tsv
      ${pin-untracked-moved.flake-file.apps.write-npins pkgs}/bin/write-npins
      jq -e '.pins.foo.repository.repo == "empty-flake"' "$lock"
      test ! -e ${outdir}/npins/flake-file-urls.tsv
    '';
  };

  # A changed URL re-pins; an unchanged one leaves the locked revision alone.
  test-npins-repin = pkgs.writeShellApplication {
    name = "test-npins-repin";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      lock=${outdir}/npins/sources.json
      ${pin-empty.flake-file.apps.write-npins pkgs}/bin/write-npins
      jq -e '.pins.foo.repository.repo == "empty-flake"' "$lock"
      jq '.pins.foo.revision = "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' "$lock" > "$lock.tmp"
      mv "$lock.tmp" "$lock"
      ${pin-empty.flake-file.apps.write-npins pkgs}/bin/write-npins
      jq -e '.pins.foo.revision == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' "$lock"
      ${pin-moved.flake-file.apps.write-npins pkgs}/bin/write-npins
      cat "$lock"
      jq -e '.pins.foo.repository.repo == "import-tree"' "$lock"
    '';
  };

  test-lon-repin = pkgs.writeShellApplication {
    name = "test-lon-repin";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      ${pin-empty.flake-file.apps.write-lon pkgs}/bin/write-lon
      jq -e '.sources.foo.repo == "empty-flake"' ${outdir}/lon.lock
      ${pin-moved.flake-file.apps.write-lon pkgs}/bin/write-lon
      cat ${outdir}/lon.lock
      jq -e '.sources.foo.repo == "import-tree"' ${outdir}/lon.lock
    '';
  };

  test-niv-repin = pkgs.writeShellApplication {
    name = "test-niv-repin";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      ${pin-empty.flake-file.apps.write-niv pkgs}/bin/write-niv
      jq -e '.foo.repo == "empty-flake"' ${outdir}/nix/sources.json
      ${pin-moved.flake-file.apps.write-niv pkgs}/bin/write-niv
      cat ${outdir}/nix/sources.json
      jq -e '.foo.repo == "import-tree"' ${outdir}/nix/sources.json
    '';
  };

  test-npins-missing = pkgs.writeShellApplication {
    name = "test-npins-missing";
    runtimeInputs = [
      (pin-missing.flake-file.apps.write-npins pkgs)
      pkgs.jq
      pkgs.gnugrep
    ];
    text = ''
      if write-npins 2> ${outdir}/missing.err; then exit 1; fi
      grep -F 'missing' ${outdir}/missing.err
      jq -e '.pins | has("empty")' ${outdir}/npins/sources.json
      jq -e '.pins | has("missing") | not' ${outdir}/npins/sources.json
    '';
  };

  test-npins-url-attrs = pkgs.writeShellApplication {
    name = "test-npins-url-attrs";
    runtimeInputs = [
      (pin-attrs.flake-file.apps.write-npins pkgs)
      pkgs.jq
    ];
    text = ''
      write-npins
      cat ${outdir}/npins/sources.json
      jq -e '.pins.queryRef.repository.repo == "empty-flake"' ${outdir}/npins/sources.json
      jq -e '.pins.queryRef.branch == "main"' ${outdir}/npins/sources.json
      jq -e '.pins.attrRev.revision == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/npins/sources.json
      jq -e '.pins.gitRev.revision == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/npins/sources.json
    '';
  };

  test-lon-url-attrs = pkgs.writeShellApplication {
    name = "test-lon-url-attrs";
    runtimeInputs = [
      (pin-attrs.flake-file.apps.write-lon pkgs)
      pkgs.jq
    ];
    text = ''
      write-lon
      cat ${outdir}/lon.lock
      jq -e '.sources.queryRef.repo == "empty-flake"' ${outdir}/lon.lock
      jq -e '.sources.queryRef.branch == "main"' ${outdir}/lon.lock
      jq -e '.sources.attrRev.revision == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/lon.lock
      jq -e '.sources.gitRev.revision == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/lon.lock
    '';
  };

  test-niv-url-attrs = pkgs.writeShellApplication {
    name = "test-niv-url-attrs";
    runtimeInputs = [
      (pin-attrs.flake-file.apps.write-niv pkgs)
      pkgs.jq
    ];
    text = ''
      write-niv
      cat ${outdir}/nix/sources.json
      jq -e '.queryRef.repo == "empty-flake"' ${outdir}/nix/sources.json
      jq -e '.queryRef.branch == "main"' ${outdir}/nix/sources.json
      jq -e '.attrRev.rev == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/nix/sources.json
      jq -e '.gitRev.rev == "a402c2c33ff3f5010eb0357d8228f27fb7083cbd"' ${outdir}/nix/sources.json
    '';
  };

  # Attributes no backend can represent fail loudly, naming the input.
  test-npins-unrepresentable = pkgs.writeShellApplication {
    name = "test-npins-unrepresentable";
    runtimeInputs = [
      pkgs.jq
      pkgs.gnugrep
    ];
    text = ''
      if ${pin-dir.flake-file.apps.write-npins pkgs}/bin/write-npins 2> ${outdir}/dir.err; then exit 1; fi
      grep -F "'subdir'" ${outdir}/dir.err
      jq -e '.pins | has("empty")' ${outdir}/npins/sources.json
      if ${pin-host.flake-file.apps.write-npins pkgs}/bin/write-npins 2> ${outdir}/host.err; then exit 1; fi
      grep -F "'enterprise'" ${outdir}/host.err
    '';
  };

  test-unflake = pkgs.writeShellApplication {
    name = "test-unflake";
    runtimeInputs = [
      (empty.flake-file.apps.write-unflake pkgs)
    ];
    text = ''
      write-unflake --backend nix
      grep unflake_github_denful_empty-flake ${outdir}/unflake.nix
    '';
  };

  test-write-lock-flake = pkgs.writeShellApplication {
    name = "test-write-lock-flake";
    runtimeInputs = [
      (empty.flake-file.apps.write-lock pkgs)
    ];
    text = ''
      echo "{ }" > ${outdir}/flake.lock
      write-lock
      [ -e ${outdir}/flake.nix ]
      grep github:denful/empty-flake ${outdir}/flake.nix
    '';
  };

  test-write-lock-lon = pkgs.writeShellApplication {
    name = "test-write-lock-lon";
    runtimeInputs = [
      (empty.flake-file.apps.write-lock pkgs)
      pkgs.jq
      pkgs.lon
    ];
    text = ''
      mkdir -p ${outdir}
      (cd ${outdir} && lon init)
      write-lock
      jq -e '.sources | has("empty")' ${outdir}/lon.lock
    '';
  };

  test-write-lock-niv = pkgs.writeShellApplication {
    name = "test-write-lock-niv";
    runtimeInputs = [
      (empty.flake-file.apps.write-lock pkgs)
      pkgs.jq
      pkgs.niv
    ];
    text = ''
      mkdir -p ${outdir}
      (cd ${outdir} && niv init --no-nixpkgs)
      write-lock
      jq -e 'has("empty")' ${outdir}/nix/sources.json
    '';
  };

  test-write-lock-npins = pkgs.writeShellApplication {
    name = "test-write-lock-npins";
    runtimeInputs = [
      (empty.flake-file.apps.write-lock pkgs)
      pkgs.jq
      pkgs.npins
    ];
    text = ''
      mkdir -p ${outdir}
      (cd ${outdir} && npins init --bare)
      write-lock
      jq -e '.pins | has("empty")' ${outdir}/npins/sources.json
    '';
  };

  test-tack = pkgs.writeShellApplication {
    name = "test-tack";
    runtimeInputs = [
      (tack-test.flake-file.apps.write-tack pkgs)
      pkgs.jq
    ];
    text = ''
      write-tack
      cat ${outdir}/.tack/pins.toml
      grep github:denful/empty-flake ${outdir}/.tack/pins.toml
      jq -e 'has("empty")' ${outdir}/.tack/pins.lock.json
      [ -e ${outdir}/.tack/default.nix ]
    '';
  };

  test-write-lock-tack = pkgs.writeShellApplication {
    name = "test-write-lock-tack";
    runtimeInputs = [
      (tack-test.flake-file.apps.write-lock pkgs)
      pkgs.jq
    ];
    text = ''
      mkdir -p ${outdir}/.tack
      echo '{ }' > ${outdir}/.tack/pins.lock.json
      write-lock
      jq -e 'has("empty")' ${outdir}/.tack/pins.lock.json
    '';
  };

  test-write-lock-unflake = pkgs.writeShellApplication {
    name = "test-write-lock-unflake";
    runtimeInputs = [
      (empty.flake-file.apps.write-lock pkgs)
    ];
    text = ''
      echo '{ }' > ${outdir}/unflake.nix
      write-lock --backend nix
      grep unflake_github_denful_empty-flake ${outdir}/unflake.nix
    '';
  };

in
pkgs.mkShell {
  buildInputs = [
    test-inputs
    test-flake
    test-flake-quoted-name
    test-flake-formatter-home
    test-flake-parts-builder-nixconfig
    test-flake-stale-lock-flake-attr
    test-bootstrap-all-inputs
    test-bootstrap-selected-inputs
    test-bootstrap-input-override
    test-flake-public
    test-flake-public-ignores-broken-app
    test-unflake
    test-npins
    test-npins-schemes
    test-npins-skip
    test-npins-follows
    test-npins-follows-other
    test-npins-follows-with-inputs
    test-npins-transitive
    test-npins-repin
    test-npins-untracked
    test-npins-missing
    test-npins-url-attrs
    test-npins-unrepresentable
    test-lon
    test-lon-lock-dir
    test-lon-follows-other
    test-lon-repin
    test-lon-url-attrs
    test-niv
    test-niv-follows-other
    test-niv-repin
    test-niv-url-attrs
    test-tack
    test-write-lock-flake
    test-write-lock-npins
    test-write-lock-lon
    test-write-lock-niv
    test-write-lock-tack
    test-write-lock-unflake
  ];
}
