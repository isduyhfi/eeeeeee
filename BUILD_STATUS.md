# Build Status

- Rebuilt `project.yml` with conventional YAML indentation and explicit `path` mappings for all source entries.
- Added a Ruby/Psych preflight that parses the actual YAML structure and reports the exact target/source index for any missing `path`.
- Updated both Codemagic workflows to `cd "$CM_BUILD_DIR"`, print the XcodeGen version and absolute spec path, and run `xcodegen generate` (English CLI subcommand).
- Static checks and ZIP integrity are performed before delivery.
- Not run here: XcodeGen generation on macOS, Xcode simulator build, real iPhone/ReplayKit validation, signed IPA.
