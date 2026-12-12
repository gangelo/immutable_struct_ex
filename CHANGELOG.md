### [2.0.0] 2026-12-12

Release

- Published [immutable_struct_ex 2.0.0](https://rubygems.org/gems/immutable_struct_ex/versions/2.0.0).
- Tagged [v2.0.0](https://github.com/gangelo/immutable_struct_ex/tree/v2.0.0) at commit
  [b61486f21092bb430ca77d9ecaa352779e598590](https://github.com/gangelo/immutable_struct_ex/commit/b61486f21092bb430ca77d9ecaa352779e598590).
- Verified package SHA-256: `c0c1fccb522a4e07e46e983d73911bb8efde5f92b0e21c233796e739d9202367`.

Breaking changes

- Require Ruby >= 3.3 and < 4.1; drop support for Ruby 3.0, 3.1, and 3.2.

Fixes

- Construct anonymous records from String keys without creating Struct constants.
- Support fields that shadow construction helpers such as members, instance_eval,
  extend, and singleton_class.
- Preserve writer protection and Hash/Struct comparison when duplicating records.
- Correct the distinct-key fixtures in comparison tests.

Changes

- Develop on Ruby 4.0.10 and test Ruby 3.3, 3.4, and 4.0 across current Linux,
  macOS, and Windows runners; retire the obsolete Travis configuration.
- Update development dependencies and address dependency advisories; remove SimpleCov.
- Add dependency auditing, code-smell analysis, API documentation validation, and
  explicit package checks to CI.
- Restrict the gem to its library and public documentation and require RubyGems MFA.
- Document shallow writer protection, copy behavior, String keys, extension contracts,
  development checks, configuration use cases, performance tradeoffs, and the
  approved release/tagging procedure.

### [1.0.11] 2024-08-03

Changes

- Update ruby gems.
- Update rexml gem to fix CVE.

### [1.0.10] 2024-02-19

Changes

- Update bundler.
- Fix post install message to remove references to dsu gem.

### [1.0.9] 2024-02-18

Changes

- Update ruby gems.
- Use rubocop-rake gem to run rubocop checks.
- Add rubocop to default rake tasks in Rakefile.

### [1.0.8] 2024-01-19

Changes

- Update ruby gems.

### [1.0.7] 2024-01-12

Changes

- Add specs to cover comparing an ImmutableStructEx against another Struct.
- Update ruby gems.

### [1.0.6] 2024-01-07

Changes

- Relax ruby version requirement to Gem::Requirement.new(">= 3.0.1", "< 4.0").
- Update ruby gems.

### [1.0.5] 2023-12-27

Enhancements

- Add github actions to run tests and rubocop.

Changes

- Ruby gem updates

### [1.0.4] 2023-12-02

Changes

- Ruby gem updates

### [1.0.3] 2023-11-01

Changes

- Ruby gem updates

### [1.0.2] 2023-08-29

Changes

- Ruby gem updates

### [1.0.1] 2023-08-17

Changes

- Ruby gem updates

### 1.0.0

Changes (not really a breaking change, but just wanted to bump to 1.0.0)

- Limit required ruby version to ~> 3.0.
- Update ruby gems.

### 0.3.0

Changes

- Update README.md file with the correct gem name.

### 0.2.3

Bug fixes

- Fix bug in specs that failed to add criteria for passing tests (e.g. ".to eq true/false") so tests could not fail.

### 0.2.2

Changes

- Restructure modules under lib/immutable_structure_ex folder.
- Make codez to create struct a little cleaner/tighter.
- Ignore .vscode folder in .gitignore file.
- Update gems and especially rake gem version to squash CVE-2020-8130, see https://github.com/advisories/GHSA-jppv-gw3r-w3q8.
- Fix rubocop violations.

### 0.2.1

Changes

- General refactors/cleanup.
- Added Immutable module; when extended on a struct, makes it immutable.
- Added Comparable module; when extended on a struct, makes it comparable to other structs and hashes.

### 0.1.1

Changes

- Added this CHANGELOG.md.

Bug fixes

- Equality method #== did not work when comparing objects whose underlying hashes were equal.
- Added #== method to compare underlying hashes by calling a.to_h == b.to_h.

### 0.1.0

Initial release.
