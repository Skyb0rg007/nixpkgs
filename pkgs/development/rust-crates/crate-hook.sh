# cargoSetupHook replaces the vendored crates, and setup-hook.sh checks the result.
nixpkgsCrates+=("@crate@")
appendToVar cargoLockOverrides @overrides@
