# Port progress journal

## 2026-12-25 — Repository bootstrap and working rules

### Objective
Create the initial project foundation for investigating native AWDL/AirDrop on Lenovo Y700 Gen 4 TB322FC running ZUXOS.

### Work completed
- Created the initial repository README on `main`.
- Created isolated development branch `port/awdl-android`.
- Added architecture, porting plan, known upstream evidence, and changelog documentation.
- Added mandatory Markdown-first working rules in `AGENTS.md`.

### Files added
- `AGENTS.md`
- `docs/ARCHITECTURE.md`
- `docs/PORTING_PLAN.md`
- `research/KNOWN_EVIDENCE.md`
- `CHANGELOG.md`

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Working branch: `port/awdl-android`
- Latest recorded commit before this journal update: `fff29ccc5d0dfe748f27d6791db06886f9f2197c`
- Branch creation and file commits were confirmed through GitHub; key files were fetched back successfully.

### Validation
- Confirmed `README.md` exists on `main`.
- Confirmed architecture, porting plan, and known-evidence files exist on `port/awdl-android`.
- No Android build, AWDL runtime test, or iPhone interoperability test has been performed.

### Known limitations
- ZUXOS Wi-Fi driver/firmware AWDL capabilities remain unverified.
- OWL portability and licensing remain to be audited.
- Mac-host AWDL evidence from the upstream project does not prove iPhone-to-Android AirDrop compatibility.

### Next action
Read `AGENTS.md` and this journal, then audit OWL source and the upstream macOS AWDL patch. Record findings and licensing before copying or adapting code.
