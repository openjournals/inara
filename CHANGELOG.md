# Changelog

`Inara` uses [SemVer][] (semantic versioning).

## Inara v1.4.0

Released 2026-12-01.

- Credit reviewers by name and ORCID. Reviewers from the review issue
  decide who is listed; `reviewers` entries in the paper's frontmatter
  add a name and ORCID, matched on the reviewer's `github` handle. See
  `docs/reviewers.md`.

- Regenerate golden test files for `pandoc/latex:3.6.4`.

## Inara v1.3.1

Released 2026-06-10.

- Add configuration for RSECon26

## Inara v1.3.0

Released 2026-01-18.

- Switch to `pandoc/latex:3.6.4`.

- Use pandoc's partials for common code in LaTeX templates.

## Inara v1.2.0

Released 2025-10-11.

- Force `tlmgr` to use 2024 packages. (Agah)

- Update example documentation with build workflow. (Charles Tapley
  Hoyt)

- Allow to add raw LaTeX in sidebar via metadata.

- Switch to `pandoc/latex:3.2.1`.

## Inara v1.1.4

Released 2024-11-06.

- HTML-escape institution names in CrossRef XML.
- Set copyright year to the year in which the article was
  publishing.

## Inara v1.1.3

Released 2024-10-24.

All contributions by Juanjo Bazán.

- Fix CrossRef XML output. The affiliations element is moved
  before the ORCID element.

## Inara v1.1.2

Released 2024-10-23.

All contributions by Charles Tapley Hoyt.

- Fix bug in the height of ROR logos.
  (https://github.com/openjournals/inara/pull/90)
- Fix bug in application of `prepare-affiliations.lua` filter.
- Fix a bug in the injection of `SOURCE_DATE_EPOCH` in tests.
  (https://github.com/openjournals/inara/pull/86)
- Fix test files. (https://github.com/openjournals/inara/pull/86,
  https://github.com/openjournals/inara/pull/85)
- Switch testing to work on tex instead of pdf.
  (https://github.com/openjournals/inara/pull/82)
- Refactor testing folders.
  (https://github.com/openjournals/inara/pull/84)

## Inara v1.1.1

Released 2024-09-05.

- Ignore failures around affiliations.

## Inara v1.1.0

Released 2024-09-04.

- Support for ROR identifiers (Charles Tapley Hoyt)
- Code cleanup

## Inara v1.0.0

Released 2024-06-10.

Initial release. May the program live long and prosper.

- *Pandoc*: 3.2.0
- *TeXLive*: 2024

[SemVer]: https://semver.org
