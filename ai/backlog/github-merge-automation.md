---
created: 2026-12-19
from: branches
---
# Keep pull requests clean on GitHub

## Question
Should fraim offer an optional GitHub Actions workflow that, when the trunk moves, merges it into
the open pull requests with the fraim merge driver and pushes the result when nothing but decisions
and lessons conflicted? The button on GitHub ignores merge drivers, so today a pull request is clean
only while its branch holds the latest trunk (`fraim sync`, then `fraim publish`).

## Why it matters
Cloud sessions and other people merge by the button, and nineteen pull requests of this repository
went that way. Known limits to design around: a push made with the default Actions token leaves the
checks of the pull request waiting for a manual approval; workflows do not run on a pull request
that
already conflicts, so the trigger has to be the push to the trunk; private repositories pay in
Actions minutes; branches from forks cannot be pushed to. It has to be tried on a real repository —
a temporary private one, with the owner's permission — before it is offered.
