# Security Policy

## Supported versions

The 1.x line is supported. Anything below 1.0 is not. Fixes land on the latest 1.x
release; there are no backports.

## Reporting a vulnerability

This project has no private disclosure channel. Report suspected vulnerabilities by
opening a GitHub issue on this repository.

Because the issue is public from the moment you file it, **do not include working exploit
code, credentials, tokens, or any secret** in the issue body. Describe the problem well
enough to reproduce, and note that you can supply further detail privately if needed.

A useful report contains:

- Which file or skill is affected, and the version or commit you tested.
- What an attacker could cause to happen, concretely.
- Steps to reproduce, minus anything sensitive.
- A suggested fix, if you have one.

## What to expect

This is a personal open-source project maintained in spare time. There is no SLA and no
guaranteed response time. Reports are triaged best-effort - expect a first reply in days
rather than hours, and bump the issue if it goes quiet.

## Scope

Nearly everything shipped here is documentation and instruction text: the skills are
Markdown files that Claude Code reads and follows. They do not run as a service, listen on
a port, or hold credentials. The realistic risk is content that misleads an agent into an
unsafe action - reports of that kind are in scope.

The one executable in the repository is the statusline shell script under `statusline/`.
It runs locally in the user's own shell, reads local session state, and makes no network
calls.
