---
title: Reviewer Credits
---

Reviewers are listed in the paper by GitHub handle, linking to their
GitHub profile. A `reviewers` list in the paper's frontmatter can add a
name and ORCID to a reviewer, so that they are credited by name, with a
link to their ORCID profile.

The list of reviewers itself comes from the review metadata passed to
Inara by the editorial bot, not from the paper. Frontmatter entries only
add details to a reviewer on that list, matched by GitHub handle;
entries for anyone else are ignored, with a warning.

## Usage

```yaml
reviewers:
  - github: janesmith
    name: Jane Smith
    orcid: 0000-0002-1825-0097
  - github: jdoe
    given-names: John
    surname: Doe
    orcid: 0000-0001-5109-3700
```

- `github` (required): the reviewer's GitHub handle. Matching ignores
  case; omit the leading `@`, since pandoc reads `@name` as a citation.
- `name`, or `given-names` and `surname`: the same formats and aliases
  as for author names (see [Author Names](names.md)).
- `orcid` (optional): a bare ORCID or an `https://orcid.org/` URL.
  Invalid ORCIDs (failing the checksum) are dropped.

## Output

| Frontmatter entry      | Shown as             | Links to        |
|------------------------|----------------------|-----------------|
| name and valid ORCID   | name and ORCID badge | ORCID profile   |
| name, no valid ORCID   | name                 | GitHub profile  |
| none                   | `@handle`            | GitHub profile  |

Without review metadata (e.g. a draft build in the authors' own
repository), frontmatter entries are shown as given.
