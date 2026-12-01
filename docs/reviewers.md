---
title: Reviewer Credits
---

By default, reviewers are listed in the published paper by their GitHub
handle, linking to their GitHub profile. Authors can add reviewers' full
names and ORCIDs to the paper's YAML frontmatter, so that reviewers are
credited by name, with a link to their ORCID profile.

**Who is listed is decided by the review issue, not by the paper.** The
list of reviewers always comes from the review (it is passed to Inara by
the editorial bot). Entries in the frontmatter can only add a name and
ORCID to a reviewer on that list, matched by GitHub handle. Entries for
anyone else are ignored, with a warning.

Reviewer names and ORCIDs must be added by the authors (with the
reviewers' consent) after the review is complete, and before the paper
is published.

**Note:** we are not ORCID members, so we cannot add peer review
activities to reviewers' ORCID records. Reviewers who want this on their
ORCID record must add it themselves.

## Usage

Add a `reviewers` list to the paper's frontmatter, with one entry per
reviewer who wants to be credited by name. Each entry needs the
reviewer's GitHub handle as `github`:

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
  case, and a leading `@` is optional (but best omitted, since pandoc
  reads `@name` as a citation and warns about it).
- `name`, or `given-names` and `surname`: the reviewer's name. The same
  formats and aliases as for authors are supported:
  - Given names: `given-names`, `given`, `given_name`, `first`,
    `firstname`
  - Surname: `surname`, `family`, `family_name`, `last`, `lastname`
- `orcid` (optional): either `0000-0002-1825-0097` or
  `https://orcid.org/0000-0002-1825-0097`. ORCIDs are checked with
  their checksum; an invalid ORCID is dropped, and the reviewer is
  listed without one.

Reviewers without a frontmatter entry are listed by GitHub handle, as
before.

## Output

In the PDF sidebar, each reviewer is shown as follows:

| Frontmatter entry      | Shown as             | Links to        |
|------------------------|----------------------|-----------------|
| name and valid ORCID   | name and ORCID badge | ORCID profile   |
| name, no valid ORCID   | name                 | GitHub profile  |
| none                   | `@handle`            | GitHub profile  |

## Previewing locally

When a paper is built without review metadata (for example, with the
Open Journals draft PDF action in the authors' own repository), there
is no review issue to check against, so all frontmatter entries are
shown as given. Builds by the editorial bot always use the reviewers
from the review issue.
