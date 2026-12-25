# Repository working rules

## Mandatory Markdown-first workflow
1. Before changing code or project files, read this file and the relevant existing Markdown handoff, progress log, decisions, and architecture notes.
2. Treat Markdown documentation and logs as the project handoff source of truth. Do not rely on chat history alone.
3. Before implementation, record the intended task and scope in the relevant log when it is a substantial change.
4. After every completed work unit, update the relevant `.md` log in the same branch/commit series. Record:
   - date;
   - objective and work performed;
   - files created/changed;
   - branch and commit SHA;
   - checks/tests actually run and their results;
   - failures, blockers, unknowns, and next action.
5. Never claim a test passed unless it was actually run. Distinguish source review, build validation, emulator tests, and physical-device tests.
6. Do not ask the user to repeat a test already documented with sufficient evidence. Ask only for genuinely missing evidence.
7. Read the current log before resuming work and continue from its recorded next action.

## Git safety
- Work on `port/awdl-android` unless the user explicitly authorizes another branch.
- Do not modify `main` except for an explicitly approved change.
- Keep commits focused and include the corresponding Markdown log update.
- Never flash firmware, alter partitions, or replace the kernel without explicit approval.

## Technical honesty
- This project targets native Apple AWDL/AirDrop interoperability.
- Do not substitute Quick Share, LocalSend, or another transport and call it AirDrop.
- Do not claim iPhone compatibility until verified with a real iPhone/iPad using native AirDrop discovery and bidirectional file transfer with SHA-256 verification.
