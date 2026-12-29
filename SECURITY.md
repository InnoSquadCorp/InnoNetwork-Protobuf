# Security Policy

## Reporting a Vulnerability

- Do not open public issues for security reports.
- Prefer GitHub private vulnerability reporting if it is enabled for this repository.
- If private reporting is not available, contact the maintainers directly before public disclosure.

Include:

- affected module and version
- reproduction steps
- expected impact
- proof-of-concept or logs if available

## Supported Versions

- 7.x is the primary supported line from the publication of 7.0.0; report against the latest published 7.x release. From that publication on, 6.x receives no further routine maintenance, as in Core after its 7.0 compatibility reset; security reports against it are still assessed according to impact. Critical 3.x reports remain triaged on a best-effort basis; no routine 3.x feature backports are promised.
- Codec byte budgets do not bound intermediate encoder allocations. Do not log message bodies or credential-bearing codec errors. Select server-specific request, response and nesting limits.

## Disclosure

- We will validate the report, assess impact, and coordinate a fix before public disclosure.
- Release notes will identify security-relevant fixes when it is safe to do so.
