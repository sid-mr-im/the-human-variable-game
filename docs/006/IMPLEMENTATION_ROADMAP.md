# Prompt 006 · Developer review

> Historical draft · 006. Prompt 007 selected the Allocator. The [production continuity](../PRODUCTION.md) and [playable screenplay](../../scripts/architect/bell.gd) supersede the survey premise, proposed chronology and alternate stair ending here.

**Pre-production only.** The playable Director’s Cut and submitted release remain unchanged. The objective is a polished public release after creative approval, production and separate release authorization. No new canon, budget or schedule is approved here. The existing documentation describes the build. These nine documents describe its assessment and a candidate successor.

## Reading order

1. [First-time player audit](FIRST_TIME_PLAYER_AUDIT.md) and [game design](GAME_DESIGN_DOCUMENT.md) identify the problem and intended experience.
2. [Story](STORY_BIBLE.md), [cast](CHARACTER_BIBLE.md) and [screenplay](SCREENPLAY.md) define proposed events, people and staging.
3. [Causal gameplay](CAUSAL_GAMEPLAY_DESIGN.md) governs permissions and observable outcomes. Where dramatic shorthand suggests an unavailable action, the rules win. Flag the scene for revision.
4. [Art](ART_DIRECTION.md) and [audio](AUDIO_DIRECTION.md) specify production and acceptance. This roadmap owns sequencing and open decisions.

## Decisions before production

| Recommendation | Alternative and reason to choose it |
| --- | --- |
| Elias helped create the error. He can lose credit and still succeed. | An outside investigator provides a cleaner moral position but less reason to fear the evidence. Consider removing Jo’s death if it excuses his behaviour in readings. |
| Keep the second bell as a local promise and the tender as a present threat. | A public vote is more immediately visible if residents cannot explain the suspension rule. Establish its procedure before any strategic choice. |
| Use phones, meetings, a laptop and actual custody. | Retain specialized equipment only for the broadcaster’s independent recording. A universal relay undermines access and uncertainty. |
| Begin with one chapter, then reconsider the proposed 70–90 minute scope. | A standalone operation with a short epilogue is viable if a full cast and five chapters exceed resources. It would need its own resolution. |
| Permit a stair ending. | A mandatory apparent death needs earlier guaranteed preparation and credible physical blocking. Resolve the conflict with the earlier finale brief explicitly. |

Resolve who can authorize Tomas’s recording, who can sign an independent objection and what qualifies as corroboration before locking the evidence tree. Proposed slice rule for testing only — two independently consenting households plus the old wording and the current allocation clause. A licensed release and duty editor approval are separate requirements. Check the fictional process with a records professional. Decide whether the player must infer the category match from testimony or can see matching form labels.

## What carries forward

- **Retain and test** the authoritative world, stable IDs, scoped receipts, history, revision, conditional transfers, save round trips, chapter replay, browser shell and export tooling. Audit coupling before reuse. Preserve legacy saves in a separate version namespace with explicit compatibility tests. Never migrate them in place.
- **Rebuild** the planning interactions, investigation spaces, timed appointments, NPC commitments, outcome discovery and evidence permissions. Do not reskin the message picker. Existing workflow tests remain useful for invariants but cannot certify the new story.
- **Replace selectively** inconsistent portraits, partial character staging and timing voices after a cast and shot review. Investigate music continuity first. Retain cleared ambient material only after listening in context.

## Sequential gates after separate approval

**A · Table read and paper play.** Stage the kitchen, shelter and apron with actors or stand-ins. Give fresh players only the in-world setup. Make them arrange two different approaches with paper evidence. A facilitator plays Mara strictly from her own observations. Stop if the most effective play is cycling every option or guessing what a label means.

**B · One playable reversal.** Build Chapter II, scenes 07–10, with a short directed lead-in drawn from I and a press-desk consequence from 11. Target 20–25 minutes including that framing. Limit geography to apron, terrace, transfer room and window. Implement a public discrepancy, a private meeting and a decision to spend time on the consent case instead. Let Mara refuse. Return to Elias outside and make him discover the result. End on Nia gaining or losing an actual opportunity. No roof climax, city expansion or full campaign production here.

**C · Finish that encounter.** Commission one approved cast set, an environment continuity sheet, directed dialogue, a single continuous score and one external-to-playable transition in each direction. Require an artist, performance direction, rights review, audio mix and browser QA. Price these from approved shot and line counts before extrapolating. No staffing or calendar commitment is implied.

**D · Try to disprove it.** Observe at least five unfamiliar players individually without a developer introduction. Record first explanations before giving hints. Ask what happened, what each person wanted, what they predicted, what would change their plan and what Elias can actually prove. Check movement, interaction, skip, pause and recovery without coaching. On replay ask for a different strategy and compare later opportunities. Repeated confusion about a basic cause blocks expansion even if players finish. No independent sessions have occurred.

**E · Expand only after review.** Lock the complete opening, then the newsroom and counsel paths, then resident verification and finale. Recheck chronology, consent and replay after each addition. Require a separate decision before any deployment.

## Browser and regression gates

The earlier preview transferred roughly 52.8 MB in a cold observation of about 27 seconds. Treat this as a warning, not a portable benchmark. Target under 50 MB compressed at first play. Start with ceilings of 18 MB engine and shell, 14 MB environment and cast, 8 MB plates, 6 MB sound and 4 MB contingency. Measure the actual export before allocating final quality. Loading an entire campaign in one pack would defeat that budget. Validate deferred content, failed fetch recovery and cache versioning before depending on streaming.

Profile hosted-equivalent local HTTP in desktop Chromium and Firefox, Compatibility WebGL 2, single-threaded WebAssembly. Record cold and warm bytes, first input, frame-time distribution, peak memory, transition stalls and restarts on identified hardware. Aim at 16.7 ms frames, investigate sustained excursions beyond 33.3 ms. Check network and console logs, denied storage, suspended audio, pointer recapture, focus loss, fullscreen and back-to-back skip. A prior hosted Chromium pointer capture timeout needs reproduction. No redesigned build has been measured.

Keep regression cases for duplicate commitment, conflicting times, cycles, stale credentials, private knowledge leakage, expired notices, absent media, route refusal and save/replay isolation. Review actual screenshots and listen at normal speed across a full run. A green suite cannot establish emotional clarity.

## Judging vetoes

**Originality** fails if the participant just completes Elias’s instruction. **Replayability** fails if public and private plans converge with identical liabilities and future options. **Clarity** fails if players cannot explain the human cost before committing. Strong images, reliable frame delivery and a moving score support those tests. They cannot compensate for failing one.
