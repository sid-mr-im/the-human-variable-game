# Verification

Third-person regression — tests/011.cjs --wall checks external camera distance and actor visibility for all four roles during both campaign routes. Firefox selects reduced motion. Inspect shoulder transfers, walls, booth access, turning, document framing, saved-room entry and return of movement after inspection. Use node tests/camera-recovery.cjs --firefox to catch an eye-level frame before the first physics step. Set REVIEW_DIR to isolate evidence.

011 — Run ./tools/godot headless --script res://tests/011.gd and serve the current web export on 8072. With playwright-core available run node tests/011.cjs --full --video and node tests/011.cjs --firefox. Archive evidence before rerunning. Check Continue, replay isolation, fallback checkpoint and the final message. Scripted input cannot establish player comprehension.

## Permanent acceptance gate

Record the commit, export, browser, profile, path and limitations. Separate static analysis, import, automated regression, rendered browser play, listening, independent review and unaided first-time acceptance. Never infer these from one another. On gameplay changes compare at least two plausible physical strategies with the notebook closed. Observe preparation, an informed refusal, recovery, participant knowledge, delayed consequences and divergence after convergence. Verify historical playback without input, skip, replay isolation, perspective continuity, accessibility and restored controls. Ask an uncoached newcomer to explain the situation, urgency, reasoning and effects.

Apply [audio policy](AUDIO.md) across new game, saves, alternate branches, replay and finale. With speech disabled verify no dialogue leakage, missing information, spurious ducking or disabled nonverbal cues. Check long and short lines, pauses, intentional skip and focus recovery at normal speed. Future voice enablement requires independent audible end-to-end verification with complete coverage, consistent casting, exact recordings, synchronization and no truncation. Earlier results below document their builds only.

Use the HTTP export as the release gate. See DEPLOYMENT.md. The following native commands support development.

Use WSL Bash from the repository. Run one Godot process at a time for reproducible measurements. The normal game starts in a 1600 × 900 window with a 1920 × 1080 design viewport. The window size can be overridden for testing.

```bash
./tools/godot version
./tools/godot import
./tools/godot editor
./tools/godot game
./tools/godot headless --quit-after 60
./tools/godot test
./tools/godot game --resolution 1920x1080 --script res://tests/run.gd
./tools/godot game --resolution 1280x720 --script res://tests/capture.gd
./tools/godot game --resolution 1920x1080 --script res://tests/performance.gd
```

## Historical native evidence for 001 · 31 December 2026

- Static checks passed for Bash syntax, LF, exact-case referenced resources and preservation of the brief after CRLF conversion. The initial repository had no commits or main scene. The original VS Code and Git ignore settings were retained.
- Windows console Godot 4.8.stable.official.6b1d9928d imported the UNC project, loaded the configured main scene headlessly and ran it graphically using Forward+ and Vulkan on the RTX 5060 Laptop GPU.
- Both test runs passed 13,883 checks. This count includes repeated assertions over 50 distinct first-window plans with a reserve and 542 combinations including engineer responses and follow-ups. Simultaneous deliveries are counted without ordering. Four successful routes and refusal are reachable. Tests check actor isolation, invalid actions, repeated commits, recovery, revisions, history and prior-only causal references.
- Engine checks cover floor, north rail and terminal collision, physical W and Shift bindings, release, click recapture, simulated focus loss, pitch, yaw, camera sweep and recovery, skip, natural handoff, proximity, pointer clicks, pause, replay and UI input ownership. Graphical captures in builds/checks/ show the opening, terrace, relay, plan, both participants, revision and review. Inspection caught an array type mismatch on the press screen. The corrected route finished.
- Windowed 1920 × 1080 camera sweep after 90 warm-up frames, 360 measured frames. Final sample averaged 165.0 FPS, median 6.06 ms and p95 6.29 ms, with 462 peak draw calls. This measures engine frame intervals for one view sweep. Startup, extended play and exported build performance remain unmeasured.
- Windows export templates were absent from the Windows Godot profile. No export preset or release was made. This submission plan was superseded.

## Hands-on checks still due

1. Watch the opening, then relaunch and skip with Space. Confirm the message remains readable. Walk with WASD, hold Shift to run and look with the mouse. Check sensitivity and the camera near benches, trees, pillars and rails. Press Esc and click to recapture. Try Alt+Tab on Windows.
2. Move to the illuminated relay facing the tower and press E. Use the mouse to select actions and confirm. Esc returns to the terrace as Elias or pauses a participant. Check that holding a movement key leaves the player still while in a menu.
3. Send the altered index to Mara and reserve the case number. File, keep the queue and request a hearing. Compare the public record with a second attempt using the shelf, sealing and the claim slip. Try the missed-contact recovery in GAMEPLAY.md and a refusal. Confirm that moving between roles never exposes the other inbox.
4. Review the numbered causes. Return to the terrace and reopen the relay to verify persistence. Replay explicitly to start over. Quitting the application ends the in-memory session.

## 002A release gate

Run ./tools/build-web and ./tools/serve-web from DEPLOYMENT.md. Use a separate terminal with Node, playwright-core 1.66.1, installed Chrome and the matching Playwright Firefox on a graphical desktop. Run one browser at a time. From the repository root with those dependencies available run the following.

```bash
node tests/browser.cjs
node tests/browser.cjs --firefox
node tests/browser_1080.cjs
```

The 1080p test opens the ordinary URL, skips the cinematic and samples repeated changes of direction. The route harness uses local HTTP by default. For authorised hosted verification set THV_URL to the verified site root ending in /. It uses real keys and button clicks with opt-in read-only state sampling. Inspect builds/browser/ and its firefox/ subdirectory for screenshots and performance.log. Check the success and refusal text and distinguish simulated blur fallback from an actual tab switch. Check for missing requests, warnings and errors. Inspect the cached transfer sizes, including any large resource fetched again. Test direct entry without ?qa too.

- Verify visible load progress, unsupported graphics messaging, explicit audio activation when media exists, skippable opening, click to recapture after browser Escape, focus pause, safe resume, responsive sizing, fullscreen where available and no scrolling.
- Exercise walking, running, orbit, obstacles, interaction during motion, planning, Mara, revision, Nia, success, replay and refusal. Check actor privacy and committed history after interruptions. Future persistent features must survive denied storage and quota failure by continuing in memory.
- Measure browser frame intervals, engine FPS, memory, time to entry, network bytes and sustained performance at 1080p on representative hardware. Aim for 60 FPS, minimum 30 and under 50 MB compressed. Browser frame callbacks can exceed rendered frames. Heap samples exclude some WebAssembly and GPU allocations. Keep browser, local engine and hosted evidence distinct.
- Before submission repeat on the authorised hosted URL in both browser families. Check quota, MIME, cache consistency across upgrades and live recovery. Native success cannot establish readiness.

## Development diagnostics

```bash
for rate in 30 60 120
do
    ./tools/godot headless --fixed-fps "$rate" --script res://tests/locomotion.gd -- "$rate"
done
./tools/godot game --resolution 1280x720 --script res://tests/stride.gd
./tools/godot game --resolution 1920x1080 --script res://tests/traversal.gd
./tools/godot game --resolution 1920x1080 --fixed-fps 30 --script res://tests/terrace_views.gd -- after
./tools/godot game --resolution 1280x720 --fixed-fps 30 --script res://tests/terrace_views.gd -- motion
ffmpeg -framerate 30 -i builds/002a/motion/%04d.png -c:v libx264 -pix_fmt yuv420p builds/002a/locomotion.mp4
```

Inspect motion for skating, clipping, lift, arm stiffness, sudden yaw and controller drift, including turns and transitions. Compare builds/002a/before/ and after/ at corresponding angles. Do not overwrite the baseline. Results and limitations are in 002A.md.

## 002B checks

Use the 002A commands above with the new browser suite. Run node tests/browser_1080.cjs --deny-storage for a direct cold load with Cache Storage blocked. Verify that the music advances and the WebAudio output contains signal after entry. The WebAudio analyser runs only in the harness. Compare the server's second request log with the cold load. Cached responses served by Cache Storage can be absent from Resource Timing.

The route harness now walks up to each colleague and uses E. It exercises a revised audit, Adrian’s preservation request, transfer release and refusal, seal and claim, witnessed playback, and recovery by recount. Space interrupts cuts. Review the witness-cut.png frame and the success, failure and notice screenshots. The engine suite also crosses the sliding door, checks the empty deck, verifies repeated input and distinguishes public and private facts. See 002B.md for results.

## Finale

The operation suite tests both routes down, both audit recipients, both counsel choices and both publication choices with and without playback. A missing tape blocks audio publication. The graphical sequence checks skip through confrontation, credits and reveal, then verifies a new run starts cleanly. The browser harness takes the full proof route through the confrontation and skips the separate refusal sequence. It retains the original four transfer routes and checks the entry gesture, WebAudio, recapture, resize and repeated payload transfers.

Final sprint local build v-558453594863b56f5ac4 passed 19,458 checks on both headless and graphical Godot 4.8. Chrome and Firefox played the full proof confrontation and skipped the refusal ending, then replayed the remaining transfer routes. Firefox also exercised the separate voices and order endings. The cold compressed payload was about 49.8 MB. Chrome movement averaged 128.8 frame callbacks per second with 8.4 ms p95. Firefox used synthetic blur when automation masked the tab switch and warned about worklet timeouts during navigation. Verify audible playback on a returning Firefox session independently. These tests are automated, with no claim of a timed human playthrough.


## 005A

Run node tests/continuation.cjs on a graphical desktop and repeat with
--firefox. Use a new Windows profile. Check the second bell, inquiry,
message, title and transfer of control in order. Check the last portrait
and first playable frame at each handoff. Compare the spoken words with
the subtitle, the recording and the manifest. Repeat with dialogue muted.
Use a new human player to evaluate motivation before agency. Record
the interpretation before offering a hint. See SCREENPLAY.md.
