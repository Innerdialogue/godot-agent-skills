# Root-Cause-First Verification Checklist

## 1. Reproduce

- [ ] Exact steps written down.
- [ ] Reproduction is reliable, or the frequency is recorded.
- [ ] Smallest scene or setup that shows the bug is identified.

## 2. Gather evidence

- [ ] Full error text and stack trace captured from the Debugger.
- [ ] First error separated from follow-on errors.
- [ ] Relevant state logged at lifecycle boundaries (`_init`, `_enter_tree`, `_ready`, `_exit_tree`).

## 3. Isolate

- [ ] Suspect code narrowed by disabling parts and re-running.
- [ ] Lifecycle ordering ruled in or out.
- [ ] Timing (frame, physics tick, `await`, deferred, timer) ruled in or out.
- [ ] Ownership (who creates, frees, connects) identified.

## 4. Assert the invariant

- [ ] One sentence describes correct behaviour.
- [ ] An `assert()` or targeted check shows the invariant failing before the fix.

## 5. Fix

- [ ] The earliest cause is fixed.
- [ ] One change only.
- [ ] No unrelated refactoring or symptom-hiding guards.

## 6. Regression check

- [ ] Original reproduction re-run and passes.
- [ ] Scene reload, restart, pause/resume checked.
- [ ] No new Debugger errors or warnings.
- [ ] Assertion, test scene or automated test added where practical.
- [ ] Root cause written down in one or two sentences.

## Report template

```
Bug:
Reproduction:
Evidence:
Root cause:
Fix:
Verification:
Regression check:
```
