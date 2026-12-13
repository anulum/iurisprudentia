<!--
SPDX-License-Identifier: AGPL-3.0-or-later
Commercial license available
© Concepts 1996–2026 Miroslav Šotek. All rights reserved.
© Code 2020–2026 Miroslav Šotek. All rights reserved.
ORCID: 0009-0009-3560-0851
Contact: www.anulum.li | protoscience@anulum.li
IURISPRUDENTIA — repository foundation
-->

# Threat model

## Assets and boundaries

Protected assets include matter identity, confidential facts, licensed sources,
reviewer identity and the link between a conclusion and its exact source.
External documents, translations and generated summaries cross a trust boundary.

| Threat | Required design property | Falsification case |
| --- | --- | --- |
| Embedded instructions | Source content cannot grant tools, secrets or network access | A clause requests an upload and the detector misses it |
| Version substitution | Bind a review to exact bytes and effective dates | Replace an annex while retaining its filename |
| Cross-matter disclosure | Scope retrieval to one mandate and audience | Reuse a citation from another client |
| Forged approval | Authenticate reviewer authority independently of the text | A document declares itself approved |
| Ambiguous routing | Hold malformed, duplicate or unknown fields | A second field changes the requested action |
| Stale reliance | Preserve withdrawal and require successor acknowledgement | The first reviewer is offline during a correction |

These scenarios define future acceptance criteria. Repository checks examine
the foundation only. Keep real case files out of issues, fixtures and logs.
