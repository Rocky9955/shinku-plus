# Security & Safety Policy

Shinku removes files on your machine when Delete mode is enabled, scans WSL distributions, and checks GitHub Releases for updates. Because mistakes in any of those paths can cause data loss or compromise a system, we treat safety and security issues as top priority.

## Reporting a vulnerability

Please **do not** open a public issue for security vulnerabilities (for example: symlink/junction traversal bypassing deletion guards, updater integrity bypasses, or command/argument injection in WSL scanning or file manager opening).

Instead, report it privately via [GitHub Security Advisories](https://github.com/Rocky9955/shinku-plus/security/advisories/new). Report it to [the original Shinku](https://github.com/handcut-sh/shinku/security/advisories/new) only if it happens there too.

Include:

- A description of the issue and affected platform(s)
- The Shinku version (`shinku-plus --version`)
- Minimal steps to reproduce

## Reporting a false positive

If Shinku marks a folder in red that contains user data (profiles, saved games, messages, logins), please open a public issue using the **Report a false positive or unsafe path** template so it can be fixed and protected immediately.
