<!--
SPDX-License-Identifier: AGPL-3.0-or-later
Commercial license available
© Concepts 1996–2026 Miroslav Šotek. All rights reserved.
© Code 2020–2026 Miroslav Šotek. All rights reserved.
ORCID: 0009-0009-3560-0851
Contact: www.anulum.li | protoscience@anulum.li
IURISPRUDENTIA — repository foundation
-->

# Validation

Use the environment in [Contributing](CONTRIBUTING.md). Run the following checks
from the repository root on the selected Linux toolchain.

```bash
make native-tools
make metadata dependencies inventory workflows source-provenance licence docs
make test-ci
make preflight
```

The tests exercise the validator commands against valid and rejected inputs.
Coverage includes statements and branches. The inventory must report zero
capabilities and zero claims. See the tool contracts in `docs/validation-tooling.md`
for the inputs and failure modes.

A passing run establishes repository checks only. Interpretation accuracy,
legal authority, professional qualifications and hosted execution remain outside
the evidence collected by these commands.
