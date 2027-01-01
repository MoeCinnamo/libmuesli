# Security Policy

## Upstream Baseline

The project `VERSION` is currently 0.1.0-dev. CI uses upstream musl 1.2.6 as
a pinned ABI reference; this is separate from the Muesli project version. As
of January 1, 2027, the upstream
[musl release history](https://musl.libc.org/releases.html) lists security
advisories affecting musl 1.2.6, including issues in `if_nameindex` and
`getifaddrs`, `regcomp`, 32-bit `qsort`, and the GB18030 `iconv` decoder.
Muesli has not independently established that every relevant fix is present
in this tree. Check the upstream advisories and the exact Muesli revision
before deployment.

The CI compatibility test uses musl 1.2.6 only as an ABI reference. Passing
CI is not a security certification. Legacy DES crypt behavior is retained
for compatibility and is not suitable for new password storage.

## Reporting a Vulnerability

Please do not disclose suspected vulnerabilities in public issues,
discussions, or pull requests.

Use this repository's private vulnerability reporting channel if one is
available. Otherwise, contact the project maintainers through a private
channel. Do not include credentials, private keys, personal information, or
real user data in a report.

Useful report details include:

- The affected commit, branch, or build configuration
- The impact and the conditions required to trigger it
- Reproduction steps or a minimal proof of concept
- The operating system, architecture, compiler, and relevant configuration
- Any known workaround or mitigation

## Coordinated Disclosure

Please allow the maintainers time to investigate and coordinate a fix before
publishing details. No response or remediation timeline is promised by this
document.
