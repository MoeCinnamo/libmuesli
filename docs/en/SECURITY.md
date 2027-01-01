# Security

Use the root [SECURITY.md](../../SECURITY.md) for the canonical reporting and
coordinated-disclosure policy. Do not publish suspected vulnerabilities in
public issues or pull requests.

The project `VERSION` is currently 0.1.0-dev. CI uses upstream musl 1.2.6 as
a pinned ABI reference, separate from the Muesli project version. As of
January 1, 2027, the [upstream musl release history](https://musl.libc.org/releases.html)
lists advisories affecting musl 1.2.6, including issues in `if_nameindex` and
`getifaddrs`, `regcomp`, 32-bit `qsort`, and the GB18030 `iconv` decoder.
This repository has not independently established that every relevant fix is
present in Muesli. Check the upstream advisories and the exact Muesli revision
before deploying it.

The CI compatibility test uses musl 1.2.6 only to validate ABI behavior. A
passing build or test is not a security certification. The legacy DES crypt
behavior is retained for compatibility and must not be used for new password
storage.
