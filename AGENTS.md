# The Human Variable

Original, browser-first psychological thriller. Elias Venn arranges circumstances. Players live with the consequences as people with their own knowledge, motives and agency.

## Every session
- Before responding to a development prompt or making substantial changes, read the relevant parts of docs/MASTER_BRIEF.md, docs/DECISIONS.md, docs/ROADMAP.md and the affected design and engineering notes. Maintain current requirements in the brief and record superseded decisions in docs/DECISIONS.md. Section 16 is a historical assignment. Later explicit user instructions supersede earlier decisions. Record changes and rationale, update affected documents and distinguish proposal, implementation and verification.
- Exercise independent judgement. Review incoming requirements and substantial changes as a creative director, narrative and gameplay designer, senior Godot engineer, architect, QA and performance engineer, first-time player and judge. Define the experience and observable acceptance checks. Address contradictions, chronology, cosmetic choices, invalid states, exploits, softlocks, input, camera, budget, licensing, integration and regression risks before building. Keep findings concise.
- Inspect Git and the real environment first. Preserve user work and existing organisation. Do not publish, buy assets, change unrelated system settings or do destructive work without authorisation. Use Bash and tools/godot from WSL with Windows Godot Standard, Compatibility, typed GDScript and exact-case res:// paths. Maintain one authoritative WSL tree. Avoid interactive shell dependencies. Keep the main scene runnable.
- Prefer small composed scenes, data where useful and stable IDs. Keep the simulation separate from UI and one authoritative world across perspectives. No unrestricted language simulation, mandatory backend or multiplayer. Avoid speculative infrastructure.
- Preserve the creative question, grounded intelligence, restrained contemporary Vesper, emotional original score and earned twists. Use original or appropriately licensed assets and record provenance and placeholders in docs/ASSETS.md. No borrowed characters, recordings, melodies or protected game assets.

## Art and sound
- Read docs/SCREENPLAY.md and docs/ART_DIRECTION.md before directing a scene. Keep the menu free of plot details. Introduce Vesper through the second bell. Give dialogue a separate speaker cue and distinguish thoughts, recordings and messages. Direct a performance for each line. Check voice and music on headphones and verify rendered eye matches. Record gaps honestly.

## Motivation before agency
- Assume a first-time player with no outside context. Introduce people through their actions, relationships and dialogue before assigning strategic roles. Before every major decision establish what is happening, why now, what this character wants, why it matters, why these options exist and what remains uncertain. Build anticipation and show consequences. Preserve mystery about motives and outcomes. Keep the situation and reason for choosing clear.
- Use physical storytelling, cinematography and dialogue. Guidance can help navigation. Avoid substituting markers, tutorials, exposition or a codex for motivation. The ultimate acceptance test is an unaided first-time human playthrough. Ask the player to explain the story, current motivation and reasoning in their own words. Record confusion and revise. Automated coverage alone cannot establish comprehension.
- Keep the illustrated, skippable and replayable opening, guided terrace and actor-specific objectives, physical POV travel, reduced motion and one control handoff. Preserve original music, independent choices and the earned finale. Validate versioned browser checkpoints across reload and browser restart, interrupted scenes, damage and unavailable storage. Keep campaign, revision and replay distinct.

- Distinguish playable facts from proposals. Keep unapproved narrative out of canon. Earn psychological insight through investigation. Give adversaries a fair chance to defeat a plan. Anchor time shifts in recognizable details and test revelations against chronology. Judge originality, replayability and clarity through unaided play.

## Hosting history
- The user superseded the competition freeze for a one-time PROMPT 009 production release of 3b97b47 to the-human-variable. See docs/DEPLOYMENT.md for the live state and rollback archive. No standing authorization for future releases. The following freeze records the earlier restrictions.

## Historical competition freeze
- The submitted Hosting release v1.0-rc and fallback v0.2b-fallback are frozen. No live deployment, replacement or rollback during review. The earlier preview authorization has been exercised. Prompt 007 authorizes only the verified completed Director’s Cut on the separate permanent site thv-second-bell. Use firebase.bell.json with explicit site. Preserve both competition versions. The director-cut branch builds only to builds/preview and serves at http://127.0.0.1:8072/. This overrides the normal output path and earlier deployment authority.

## Permanent browser release contract

- Target hosted desktop Chromium and Firefox with keyboard and mouse. Use Godot Compatibility, WebGL 2 and WebAssembly. Export single-threaded by default. Windows is the development host. Native runs are development evidence only.
- Before implementing any feature, review browser support, GPU and download cost, permissions and failure modes. Avoid native-only APIs and unsupported rendering paths. Prefer baked detail, measured geometry budgets and carefully composed lighting. Preserve realistic characters, motion, physics, photographic surfaces and original music.
- Require a user gesture for audio and pointer lock. Handle Escape, recapture, fullscreen, focus loss, tab suspension and responsive sizing. Use browser-compatible audio and storage. If persistence fails, keep playing in memory and explain unsaved progress.
- Follow docs/DEPLOYMENT.md. Build with ./tools/build-web into builds/web/ and serve with ./tools/serve-web. Firebase Hosting Spark is static only. No mandatory backend, paid services or billing. Require explicit user authorisation before any external release, preview or rollback. Treat all delivered assets and code as public. Never include credentials or private configuration. Prevent cross-version cache mixing.
- Aim below 50 MB compressed initial transfer and 60 FPS with 30 FPS minimum. Measure browser frame times, memory, loading and transfer. Monitor Hosting usage. Validate the actual HTTP export cold and cached, through complete gameplay, with console and network inspection in both browser families. Verify the hosted release before submission.
- For every prompt perform the adversarial review above. Read selectively, search targeted files, make incremental changes and avoid redundant reads and rewrites. Keep progress and milestone handoffs concise. Surface material risks, blockers and decisions promptly. Protect correctness, testing, review and creative quality regardless of token budget.

## Regression contract
Enforce all invariants in section 12. Gate decisions by actor knowledge and world facts. Validate prerequisites, exclude cycles, prevent double commits, preserve history during revision and carry real differences through convergence. Explain blocked actions without leaking secrets. Make effects and causes inspectable. Keep replay separate. Switching perspective cannot transfer private knowledge. Restore input after skip, handle missing optional media gracefully and verify round trips when saves exist.

Actually run import, tests and relevant gameplay before claiming success. Test alternate strategies, invalid transitions, recovery and repeated input. Separate static, headless, graphical, manual and performance evidence. Reassess against acceptance checks, fix failures and report remaining limitations. Add regression tests with fixes.

## Operation 01
- See docs/002B.md for baseline evidence and docs/DEPLOYMENT.md for the fallback. Preserve v0.2b-fallback and verify the final sprint against the physical rooms, private receipts, conditional transfer, review and optional counsel investigation. Keep public register inspection separate from private press access.
- Keep signed Sound continuation data and source takes in ignored builds/. Only ship reviewed runtime audio. Respect the versioned cache and test network fallback when storage is absent. Keep the browser release contract in force.

## Scope
The hackathon targets 8–12 minutes by 31 Dec 2026 23:59 IST (1 Jan 2027 02:29 SGT). Recompute time, reserve testing, packaging and demo time. Protect a playable composable operation, participant agency, persistent consequences, revision, convergence and a verified hosted web release. Preserve time for presentation. Cut extra geography and cast first. Longer-term targets and finale constraints are in the brief, independent of this deadline.
