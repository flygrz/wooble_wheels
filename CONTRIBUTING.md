# Contributing

Before submitting a change:

1. Run **Wobble Wheels: Run deterministic tests** and
   **Wobble Wheels: Check asset credits** from the VS Code task palette, or run
   `python3 tools/run_tests.py` and `python3 tools/check_asset_credits.py`.
2. Keep changes compatible with Luanti 5.17 or newer on Linux desktop.
3. For every added or changed third-party asset, update
   `docs/ASSET_CREDITS.md` and include the applicable license notice in
   `docs/licenses/`. Do not add assets without verified redistribution rights.
4. Do not include credentials, personal data, or unrelated generated files.

The deterministic tests use an isolated temporary world and do not modify a
normal Luanti installation or world. The asset-credit check uses only Python's
standard library.
