lib:
let
  inherit (lib) mkOption types;

  opt =
    type: default: description:
    mkOption { inherit type default description; };
in
# Pin keys, rendered as their snake_case pins.toml key.
{
  excludeFollow = opt (types.listOf types.str) [ ] ''
    `all_follow` names to skip for this pin (`flake:`/`tack:` prefixes and `*` allowed).
  '';
  fetchMode =
    opt
      (types.nullOr (
        types.enum [
          "eval"
          "build"
        ]
      ))
      null
      ''
        When tack fetches a `fetch` pin: during evaluation (`eval`) or in a
        fixed-output derivation at build time (`build`). null uses `[tack] fetch_mode`.
      '';
  frozen = opt (types.nullOr (types.either types.bool types.str)) null ''
    Hold the pin at a commit (a rev string) or at its locked rev (`true`).
    Only valid on a pin, not on a group.
  '';
  group = opt (types.nullOr types.str) null ''
    Group the pin belongs to, so `tack update <group>` and `[groups.<name>]` apply to it.
    Only valid on a pin, not on a group.
  '';
  keepInputs = opt (types.listOf types.str) [ ] ''
    Inputs to keep even though `omitInputs` or `[omit_inputs]` would drop them.
  '';
  omitInputs = opt (types.listOf types.str) [ ] ''
    Inputs of this pin (and its children) that tack drops and never fetches
    (`flake:`/`tack:` prefixes and `*` allowed). An omitted input evaluates to
    null, so only omit inputs nothing evaluates.
  '';
  patches = opt (types.listOf types.str) [ ] ''
    Patches tack applies to the pin, in order: pull request or commit urls,
    shorturls, or files relative to `.tack`.
  '';
  signers = opt (types.listOf types.str) [ ] ''
    Names from `flake-file.tack.signers` whose keys must have signed this pin's
    commits before `tack update` moves it. Git pins only.
  '';
  tag = opt (types.nullOr types.str) null ''
    Follow the newest release tag matching this template, e.g. `v{version}`.
  '';
  tagsFrom = opt (types.nullOr types.str) null ''
    Repo url or page to read tags from when the pin url is not a git remote.
  '';
}
