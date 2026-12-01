# Security policy

## Reporting a vulnerability

Please report security issues through
[private vulnerability reporting](https://github.com/Wh1teHatUn1c0rn/autoserver/security/advisories/new)
rather than a public issue, and allow time for a fix before discussing it in the open.

Include the version (the release or commit you used), what you ran, and what happened.

## What counts

- Terraform that creates something less protected than the README says, for example:
  - an unencrypted volume or bucket
  - a bucket with public access
  - SSH or MySQL reachable from more than the documented sources (HTTP from anywhere is by design)
  - IMDSv1 left enabled
- The database password appearing in Terraform state, the generated inventory, the repository or Ansible output.

## What does not

- HTTP open to the internet on the web server, and open egress: the web tier is public by design.
- Running costs, and the limits listed under Notes in the README.

Only use this on systems you own or are authorized to test.

## Supported versions

The latest release is supported. Fixes go to `main` and into the next release; older versions are not patched.
