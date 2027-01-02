# Contributing

1. Branch from `main`; use [Conventional Commits](https://www.conventionalcommits.org).
2. Run `dart format .`, `flutter analyze`, and `flutter test` before opening a PR.
3. Never commit secrets, keystores, `.env`, `google-services.json`, or `key.properties`.
4. CI (`test / Format, analyze, and test`) must pass; PRs are squash-merged.

## Tests

- Name test files `<subject>_test.dart`, after the source file or the behaviour they cover.
- Place them in the folder matching `lib/`: `test/app/`, `test/core/<area>/`, `test/data/`, `test/features/<feature>/` or `test/l10n/`. Native project checks go in `test/platform/`.
- Put shared helpers and fakes in `test/support/`, without the `_test` suffix. Test files do not import each other.
