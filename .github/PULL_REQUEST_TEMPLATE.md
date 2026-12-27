## Summary

<!-- Briefly describe what this change does and why. -->

## Checklist

- [ ] `blood check`, `blood test`, and `blood lint` pass
- [ ] If adding a rule to `src/rules/known.blood`:
  - [ ] Confirmed the folder is rebuilt or re-downloaded automatically (no profiles, saves, messages, or logins)
  - [ ] Added a matching test entry in `tests/known_tests.blood`
- [ ] If touching deletion or guard logic (`src/rules/guard.blood`, `src/system/remove.*`, `src/system/protect.c`):
  - [ ] Explained the safety invariants and added tests in `tests/guard_tests.blood`
