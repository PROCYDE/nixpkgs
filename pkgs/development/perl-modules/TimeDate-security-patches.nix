# Backports of upstream TimeDate 2.37 security fixes for Date::Parse
# (quadratic-time parsing; GHSA-g2g8-x385-9cv3 / CVE-2026-124547 and
# GHSA-7m4f-44h5-c839 / CVE-2026-124548), applied on top of 2.33.
# Consumed by pkgs/development/interpreters/perl/default.nix.
[
  ./TimeDate-CVE-2026-124547.patch
  ./TimeDate-CVE-2026-124548.patch
]
