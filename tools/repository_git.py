# SPDX-License-Identifier: AGPL-3.0-or-later
# Commercial license available
# © Concepts 1996–2026 Miroslav Šotek. All rights reserved.
# © Code 2020–2026 Miroslav Šotek. All rights reserved.
# ORCID: 0009-0009-3560-0851
# Contact: www.anulum.li | protoscience@anulum.li
# IURISPRUDENTIA — repository inventory
"""Inspect the actual local Git root, branch, index and private-path ignores."""

from __future__ import annotations

import os
from pathlib import Path

from command_runner import ChildUnavailableError, run_child
from repository_policy import EXCLUDED, PUBLIC_PATHS, InventoryIssue, admit_root

PRIVATE_PROBES = ("docs/internal/probe.md", "docs/internal/nested/probe.json")
MAX_GIT_BYTES = 1_048_576


def inspect_repository_git(root: Path) -> tuple[InventoryIssue, ...]:
    """Run bounded read-only Git queries without revealing native error text.

    Parameters
    ----------
    root : pathlib.Path
        Checkout of main or the exact detached revision selected by hosted CI.

    Returns
    -------
    tuple of InventoryIssue
        Root, branch, remote, tracked-publication and private-ignore diagnoses.
        An unborn main is valid; a containing parent repository is not.

    Notes
    -----
    Git is a required host executable. This does not qualify its binary build,
    repository history, hooks, remote transport or hosted settings.
    """
    admitted = admit_root(root)
    if isinstance(admitted, InventoryIssue):
        return (admitted,)
    root = admitted
    reasons: list[InventoryIssue] = []
    commands: tuple[tuple[str, ...], ...] = (
        ("rev-parse", "--show-toplevel"),
        ("branch", "--show-current"),
        ("remote",),
        ("ls-files", "--cached", "-z"),
        ("check-ignore", "--no-index", "-z", "--stdin"),
    )
    queries = list(commands)
    outputs: list[str] = []
    for arguments in queries:
        try:
            returncode, raw = run_child(
                ["/usr/bin/git", "--no-optional-locks", "-c", "core.fsmonitor=false", *arguments],
                cwd=root,
                input_bytes=("\0".join(PRIVATE_PROBES) + "\0").encode("utf-8"),
                timeout=15,
            )
            stdout = raw.decode("utf-8", errors="strict")
        except (ChildUnavailableError, UnicodeError):
            return (*reasons, InventoryIssue("git", "git_query_unavailable", 3))
        if len(raw) > MAX_GIT_BYTES:
            return (*reasons, InventoryIssue("git", "git_output_limit"))
        if returncode != 0 and arguments[0] != "check-ignore":
            return (*reasons, InventoryIssue("git", "git_query_unavailable", 3))
        outputs.append(stdout)
        if arguments[0] == "remote" and stdout == "origin\n":
            queries.extend(
                [
                    ("remote", "get-url", "--all", "origin"),
                    ("remote", "get-url", "--push", "--all", "origin"),
                ]
            )
        if arguments[0] == "branch" and not stdout:
            queries.append(("rev-parse", "--verify", "HEAD"))
    if outputs[0].rstrip("\n") != str(root):
        reasons.append(InventoryIssue("git", "not_repository_root"))
    if not outputs[1]:
        revision = outputs[5].strip()
        if (
            outputs[2] != "origin\n"
            or os.environ.get("GITHUB_ACTIONS") != "true"
            or os.environ.get("GITHUB_REPOSITORY") != "anulum/iurisprudentia"
            or os.environ.get("GITHUB_SHA") != revision
        ):
            reasons.append(InventoryIssue("git", "unverified_detached_head"))
    elif outputs[1] != "main\n":
        reasons.append(InventoryIssue("git", "branch_not_main"))
    if outputs[2]:
        allowed = {
            "https://github.com/anulum/iurisprudentia\n",
            "https://github.com/anulum/iurisprudentia.git\n",
            "git@github.com:anulum/iurisprudentia.git\n",
        }
        if outputs[2] != "origin\n" or any(url not in allowed for url in outputs[-2:]):
            reasons.append(InventoryIssue("git", "unexpected_remote"))
    for name in sorted(set(outputs[3].split("\0")) - {""}):
        if name not in PUBLIC_PATHS or any(
            name == item or name.startswith(item + "/") for item in EXCLUDED
        ):
            reasons.append(InventoryIssue("git_index", "unapproved_tracked_path"))
    if set(outputs[4].split("\0")) - {""} != set(PRIVATE_PROBES):
        reasons.append(InventoryIssue(".gitignore", "private_paths_not_ignored"))
    return tuple(reasons)
