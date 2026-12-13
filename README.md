<!--
SPDX-License-Identifier: AGPL-3.0-or-later
Commercial license available
© Concepts 1996–2026 Miroslav Šotek. All rights reserved.
© Code 2020–2026 Miroslav Šotek. All rights reserved.
ORCID: 0009-0009-3560-0851
Contact: www.anulum.li | protoscience@anulum.li
IURISPRUDENTIA — repository foundation
-->

# Iurisprudentia

Iurisprudentia is an architecture for tracing a legal question from the wording of a source to a human review decision. It belongs to the Agentic Coordination, Assurance and Continuity Systems group.

**Current scope.** This checkout contains repository validation tooling and documentation only. There is no interpretation, signing or filing command, no registered record format and no legal service.

## A change that matters

Imagine that a draft agreement refers to a delivery schedule in an annex.
The annex changes after review. A reader needs to see which conclusions used
the earlier schedule, which obligations may have changed and who can reopen
the matter. The design preserves the earlier review and marks dependent
conclusions for reassessment. An unrelated clause keeps its own evidence.

| Question | Evidence the design requires |
| --- | --- |
| Which rules could apply? | Jurisdiction, forum, relevant date and facts still in dispute |
| What supports the reading? | Exact edition, article or clause, source span and contrary authority |
| Who can act? | A separate mandate, an identified reviewer and any required professional referral |
| What changed? | A version comparison and a record of affected conclusions |

## Explore the foundation

Read the [architecture](ARCHITECTURE.md), [threat model](docs/THREAT_MODEL.md)
and [validation guide](VALIDATION.md). The [contribution guide](CONTRIBUTING.md)
describes the pinned tooling. Use synthetic examples only. Report security
issues through [private disclosure](SECURITY.md).

## Licence

Source is licensed under [AGPL-3.0-or-later](LICENSE). A commercial licence is available through the contact in [NOTICE](NOTICE.md).

<!-- logo-block:start -->
<p align="center">
  <img src="docs/assets/anulum_logo_company.jpg" height="70" alt="ANULUM">
  <img src="docs/assets/fortis_studio_logo.jpg" height="70" alt="Fortis Studio">
</p>
<!-- logo-block:end -->

## Text and data mining reservation

The rightsholder, Miroslav Šotek (ANULUM), expressly reserves the use of the
works in this repository for text and data mining, including the collection of
this content for, and its use in, training, fine-tuning or evaluating machine
learning and artificial intelligence models, in accordance with Article 4(3) of
Directive (EU) 2019/790 and the national provisions transposing it.

No permission for such use has been granted beyond what the licence in
`LICENSE` grants. This reservation does not change that licence: uses the
licence permits remain permitted on its terms, including its attribution and
share-alike conditions.

Reservation made on 2026-12-13. Requests for permission: contact the
rightsholder through the contact listed in this repository.
