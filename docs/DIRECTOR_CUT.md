# Director’s Cut · handoff

**Historical reference.** Preserve compatible craft and engineering details. For current requirements use [the brief](MASTER_BRIEF.md), [story bible](STORY.md), [audio policy](AUDIO.md) and [handoff](PRODUCTION_HANDOFF.md). Prior controls, plot variants, milestone tasks and publication directions are superseded.

The RC and fallback were frozen during this milestone. Work on director-cut. The
authorised preview uses a dedicated Hosting config and an expiring channel.
Use ./tools/build-web and ./tools/serve-web on 127.0.0.1:8072. The production
firebase.json still points at builds/director/rc. Keep keys, profiles, source
takes and acquisition tools under ignored builds or outside the project.

## Implemented

Read SCREENPLAY.md before revising a scene. The second bell introduces the city. The opening stages the blackout
and hearing as remembered events. The player sees Elias receive the message
and approach the relay. The room cuts use the tower exterior, a portrait and
a camera match at the eyes. Reduced motion uses fixed compositions. The
actor-specific station dialogue, public notices and player ledger preserve
the different evidence paths.

The web menu uses a versioned localStorage checkpoint with a previous copy.
The checksum catches damage. The decoder validates the decision sequence on
a fresh candidate and compares resulting history and knowledge before
installing it. Room entrances are safe resume points. The saved terrace
pose anchors returns. Drafts, playback cursors and momentary interactions
are transient. A chapter replay runs in memory. A new campaign requires
confirmation when a checkpoint exists. Revision changes the queued action
inside the current history.

## Audio

Kokoro 82M v1.0 ONNX q8 via kokoro-js ran locally on CPU. The host has an
RTX 5060 Laptop GPU with 8151 MiB. GPU inference was unnecessary for this
pass. Chatterbox is a larger alternative with expressive controls and a
different Python environment. It was not auditioned. Use the included
voice identities rather than cloning a real person. The model weights are
Apache 2.0. No model or voice embeddings ship. The manifest records 96 clips across 11 roles, cast,
text, delivery notes, speed, asset paths and durations. The second pass uses separate phrase rates and deliberately timed pauses on 20 performances. The first takes used a fixed pace per character. The model does not interpret the direction notes.

The menu score uses an explicit play gesture. The score runs across POV changes. The old timed seeks and stalled-position
restarts were removed. Ambience crossfades, dialogue has a separate bus
and speech ducks the score. The single foreground speech queue stops when
a scene is skipped. The old code could reset music at each cue and loop
boundary. These are plausible interruption sources. The reported audible
dropout has not been reproduced by listening.

## Remaining review

Listen to the cast, dialogue balance, score seam and browser focus recovery
on headphones. Inspect the actor approach and the eye match frame by frame.
The staff rigs support upper-body and head movement. Facial performance,
fine hand actions, true layered parallax, spatial mix and continuous
conversation history need further work. Test the full experience with a
first-time human player. Ask for their account before giving any help.
Record failures against the eight questions in SCREENPLAY.md.

## Verification

Use ./tools/godot test, tests/browser.cjs and tests/continuation.cjs with
Playwright on a graphical desktop. Run browsers separately so focus loss
does not pause a different test. The continuation runner opens a disposable
Windows profile because Firefox storage failed on the UNC share. The first
Chrome route reached the confrontation before focus loss. Firefox restored
Mara after browser restart and restored the revision screen after refresh.
The subsequent decision timed out in the initial profile test. See the
latest results below.

The 005A pass has a plot-free illustrated menu, distinct speaker cues,
a roughly 71-second opening, and a title over the terrace. The existing
photographic sky supplies cloud detail. The night shader adds a moon and
stars. The new portrait is a single image with slow camera movement.
The original premiere cover remains in the tree. The package script
selects the Director’s Cut artwork for preview only.

Godot 4.8 imported the sources and passed 19,503 headless checks.
The 96 MP3s include two new lines at the flooded shelter. The bus diversion strands residents in a storm surge. The original brief did not specify the emergency. The pre-surge Chrome request measured
approximately 53.6 MB and took 27.4 seconds to become ready. This exceeds
the 50 MB target. Revisit compressed textures and loading costs before
the next milestone. The browser measured output signal and a separate
speech transport. This is not a headphone review. See builds/second-route.log
and builds/browser for local evidence. No independent human test yet.

The pre-surge Chrome run reached the proof, inquiry and voices endings
with accelerated finale skips, plus seal and claim. The fourth route
stalled when the game stopped receiving W input in the press room.
Browser automation received a focus recovery retry. The fourth ending
has headless coverage. Check the actual keyboard handoff separately.


The plan now starts with the objective of getting Nia into the booth.
The left column explains what Mara could do. The right column explains
the credentials Nia could use. The forecast names possible outcomes.
The revision view explains what actually applies to that transfer.
The restored relay needs a free cursor. The shell now reads the intended
input mode before requesting pointer lock.


## Preview and continuation evidence

The seven-day preview is https://the-human-variable--director-cut-akzingkd.web.app/
The channel release 49ffe60efc7468b7 serves v-e5f5003d3de96cb0997c from
commit 0cfadf8. All nine downloaded files matched the local export.
The live entry still points to v-558453594863b56f5ac4. No production
deployment was performed. Do not promote the preview.

After a complete Firefox restart, Continue restored Mara while the tower
cut was interrupted. A refreshed revision screen retained the conditional
queue. The player changed it to a case number, reached Nia and played her
first line. The previous checkpoint recovered a corrupted primary.
Simulated unavailable storage showed a warning and allowed play.
The fix passes the destination input mode to the browser before a
Continue gesture. See builds/plan-firefox.log and builds/plan-hosted-verify.log.
The browser run measures playback, not performance quality.
