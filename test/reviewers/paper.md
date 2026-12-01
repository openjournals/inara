---
title: Reviewer credits test paper
authors:
  - name: Arfon M. Smith
    orcid: 0000-0002-3957-2474
    affiliation: 1
affiliations:
  - index: 1
    name: Open Journals
date: 2026-12-01
# Reviewer details. Only reviewers listed in the review issue (passed to
# inara via the article info file) are shown; these entries add a name and
# ORCID, matched on the GitHub handle.
reviewers:
  - github: janesmith            # matched case-insensitively to @JaneSmith
    name: Jane Smith
    orcid: 0000-0002-1825-0097
  - github: '@jdoe'              # leading @ is optional
    given-names: John
    surname: Doe
    orcid: https://orcid.org/0000-0001-5109-3700
  - github: NameOnly             # no ORCID: name links to GitHub
    name: Name Only
  - github: BadOrcid             # invalid ORCID is dropped
    name: Bad Orcid
    orcid: 0000-0002-1825-0098
  - github: notareviewer         # not in the review issue: ignored
    name: Not A Reviewer
    orcid: 0000-0002-1825-0097
---

# Summary

This paper exists to test how reviewer credits are rendered.
