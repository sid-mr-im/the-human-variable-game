# 007 · The Second Bell · production handoff

**Historical reference.** Preserve compatible craft and engineering details. For current requirements use [the brief](MASTER_BRIEF.md), [story bible](STORY.md), [audio policy](AUDIO.md) and [handoff](PRODUCTION_HANDOFF.md). Prior controls, plot variants, milestone tasks and publication directions are superseded.

Creative approval selects B. This supersedes the design hold and the speculative A dialogue in 006. The competition freeze applied at 007 and was superseded for 009. Keep the existing build accessible for regression. Use the shipped scene text and rules in scripts/architect/bell.gd for the production continuity.

**Preflight** — A questionnaire no longer causes the deaths. Eight years ago the committee prioritised the Exchange. Elias certified the allocator after a zero-seat Eastbank test. Saye used it seven years ago and Ruth relayed the result. Jo drowned during the rescue. Yesterday’s missing test in the renewal is actionable. The winter meeting creates evidence against Elias. The terminal coalition must have separate motives, a witnessed means and a mistaken belief, with no survival signal before the credits finish. History must be reproducible by replaying legal actions only. A fast player must not see secret evidence through condition labels. Require adversarial replay before release.

**Hosting** — Authenticated projects:list matched the-human-variable 944434674685. Firebase CLI cloudbilling check returned false. Created empty separate Hosting site thv-second-bell. Only firebase.bell.json is for this release. Never deploy the default config. No upload yet.

## Milestone record

7f0b7f5 preserved the approved design record. 12456e4 introduced the branching browser campaign. The subsequent pass includes the physical transfer sets, an editable appointment draft, independent counsel action, versioned history recovery, new artwork and separate player outcomes. The historic prototype remains at ?archive and uses its existing storage keys. Its checkpoint format stays untouched. Production uses thv.bell.1 with two slots. A hash detects corruption. A legal action replay reconstructs facts rather than accepting saved truth flags.

Run tools/godot import, tools/godot test and tools/godot headless --script res://tests/bell.gd. Export with tools/build-web and serve locally with tools/serve-web. Use tests/bell.cjs and its --firefox switch separately with playwright-core. Diagnostic state is opt-in with ?qa. Use a disposable profile. Timing is mechanical and excludes human reading unless explicitly stated.

**Red team** — The first draft let stored testimony leak into a press choice without a supplied reference. Added the share prerequisite. The witness block needed a recovery route. A published hold now lets Nia challenge the redaction even without audio. Draft revision removes only unsent steps. The first physical capture showed Elias obscuring two other characters. Disable the old walker while the campaign directs those rooms. Never show the new service deck shot between the fall and credits.

**Rollback** — The only deployment configuration for this line is firebase.bell.json. Use the Hosting dashboard for thv-second-bell specifically and restore the last verified version for that site. If this is its first release and it must be withdrawn, disable only this site using an explicit site selection. Do not promote a channel, revert or disable the default site. Never replace a release via firebase.json.

## Production continuity and challenges

I · The Second Bell — Play Nia’s edit while Tomas is still alive. Two bells promise another crossing. The school floods after all six buses are diverted. Tomas’s appeal fails. Keep the public gap or protect his handwritten times. Winter minutes establish Adrian’s conflict rule. At dawn the old zero-seat result reappears beside the new assurance of citywide coverage.

II · The Necessary Lie — The shift, transfer lists and counsel’s city interview are discoverable in pairs. Book the encounter, decide what goes on record, spend the single witness and specify appointment timing and fallback. A public self-interested filing can make Adrian keep the very reel he is trying to stop Elias hearing. Mara can decide whose shift to sacrifice, seal the tape privately or let it go when permitted. The cart looks the same either way. Elias has to obtain a new observation.

III · The Cost of Knowing — A private time is useful only with actual access. An exception can leave the operator exposed. A blocked hearing can still support a redaction challenge. Ruth trades testimony for protection. Celia prefers confidentiality. Adrian can sacrifice his prospective city job, reveal his old advice or defeat certification. The tape never authenticates the signature by itself.

IV · The Human Variable — Allocating a single bus elsewhere breaks the Exchange guarantee. The dilemma was foreseeable when Elias signed. Saye can publish first. The winter booking record gives Nia independent grounds to confront him. Elias attaches either the omitted test or the command history to the disputed access record. A secondary recipient and the decision to risk real addresses survive the lockout. The service deck, switch, second signature and removal order all predate the fall.

V · Checkmate — Nia chooses the defensible claim. Fear for witnesses, institutional self-protection and private revenge converge on the platform. Adrian can strip the attachment before signing. An independent copy may still matter. Nia’s warning or possession of his phone changes the evidence against the group. Keep the fall, blackout and immediate consequences before credits. Do not reveal survival or show a search result until after credits. The attempted change to the deck order is the final unresolved threat.

**Critical limitations** — This is a compact illustrated interactive thriller with one central multi-party operation. The later chapters resolve it. The staging does not simulate a freely traversable city. The coalition’s rapid escalation is the highest-risk emotional beat. The painted and realtime cast differ, and the voice track is partial. No cold human comprehension result can be inferred from automation.

## Release validation · 1 January 2027

The Director’s Cut is live on https://thv-second-bell.web.app/. Runtime source c69dfed37c5f9e7360c4e6004ba6522b5b043fc1 on director-cut. Candidate v-bc50cca4ef2e473e7471, deployed with project and site specified in both the command and config where applicable. All nine responses matched local bytes independently after release. The submitted site still pointed at v-558453594863b56f5ac4. No billing or fallback action.

- Imported and checked Godot 4.8 Standard. Existing suite reported 19,503 checks and zero failures. New scenarios cover adversarial preservation, claim receipt vs unseen seal, revision before commitment, refusal, four verdicts, tamper rejection, branch isolation and 1,200 seeded histories. These are sampled routes, not exhaustive proof.
- Desktop local HTTP, final release, 1360 × 768. Automated Chromium completed 68 steps in 71.136 seconds and Firefox completed 69 in 71.238 seconds. Cold menu 21.960 / 18.979 seconds and warm reload 1.488 / 17.241 seconds. Measured resource transfer about 56.9 MB each. Above the 50 MB aspiration. A separate profile is needed to characterize peak GPU and memory usage.
- Chromium median / p95 requestAnimationFrame interval 7.9 / 8.1 ms and Firefox 15.54 / 16.18 ms in the final local runs. Maximum frames 123 / 109 ms. Raw logs in builds/007chrome.log and builds/007ff.log. Frame callbacks measure browser scheduling, not independent GPU throughput. Loading prepares the actual viewpoints before the menu appears. Spike during the first walk fell from seconds to around a tenth of a second in Chromium.
- Both profiles restored the end, replayed from Chapter II without overwriting the original, resumed from pause and recovered the penultimate decision after the primary was deliberately corrupted. Reviewed rendered kitchen, transfer, gallery, newsroom, menu, final message and handoff captures. The browser mix had nonzero output and a single score start across scenes. This does not establish performance quality or audibility on another device.

**Hosted Chromium** — Automated reading pace, 315 ms per subtitle word with a 2.5 s minimum and additional camera/interaction waits. The public site reached the first transfer decision at 221.243 seconds, then completed all five chapters through the post-credit message and end card in 484.914 seconds. Cold menu 24.337 s, warm 1.663 s, measured cold resources 54,117,774 bytes. Median and p95 frame callbacks 7.7 / 8.1 ms. Longest 123 ms. One play event and 486.07 seconds of score clock. Continue, separate replay, pause and backup recovery passed. No unaided human playthrough or independent subjective audio validation. Tag v2.0.0-second-bell includes this evidence. Its only change after the exported runtime commit is this handoff.

### PROMPT 009 handoff
008 revised finale dialogue only. Keep the spanner, ferry time and altered log as clues. The lockout motive belongs after credits. Branch IDs and logic unchanged, 1,200 Bell runs passed. Review the confrontation at reading speed next. Local only, no deployment.
