# Browser release runbook

## Production · v2.2.1 · first-frame camera correction

[Public site](https://the-human-variable.web.app/) · Firebase project the-human-variable (944434674685), default Hosting site only, billing disabled. Live **2027-01-02T06:07:57.535Z** according to Firebase release **1798870077535000**, version **a7b1606b715a539f**, source **54b1c6202ca362070e538ee76f6aa2fd624698bb**, bundle **v-821dd19b588e02fc17be**. All nine production response bodies matched the tested export and [manifest](production-221.sha256). Preserved in builds/patch22 alongside local.json. No additional services. This completes the authorized camera release.

Hosted verification — Public entry returned 200 without QA flags. Chrome completed 39 actions through the final message, Continue, pause, isolated chapter replay, damaged-save fallback and resumed movement. Cold menu 66.253 seconds with 53,132,262 resource bytes in a concurrent run. Firefox restored Nia at 2.76 metres on the first reported frame and accepted movement. Both full patch routes ran locally. No independent first-time comprehension result.

The camera now starts outside the character before the first physics tick. The uninterrupted local film, Chrome and Firefox campaign routes, inputs after recovery and isolated replay passed. The nominal rollback target remains v2.1.0, release 1798804085398000, using the procedure below. The immediate predecessor v2.2.0 retains the transient recovery framing defect. Do not use the default firebase.json. Record any separately authorized rollback as a new event.

## Historical production · v2.2.0 · third-person campaign

Firebase Hosting reports **2027-01-02T05:53:12.054Z** for release **1798869192054000**, version **d66df01c4231167d**, bundle **v-b5a96924944a64b52c20**, source **f05cf38126b3dc8c93c7e9a21555648c3bb6d48c**. The explicit third-person production instruction authorized this replacement. Only [the-human-variable](https://the-human-variable.web.app/) on project 944434674685 changed. Billing was disabled. No services were enabled. The default firebase.json targets an obsolete tree.

The fresh export, tested snapshot and Hosting-only candidate under builds/shoulder2 matched. GET / returned 200. All nine HTTPS response bodies matched [the release hashes](production-022.sha256). Chrome and Firefox completed distinct local campaigns with normal and reduced motion, save recovery and isolated replay. The unskipped opening reached Elias automatically. On Hosting both routes finished. Firefox recovered the correct backup but sampled an eye-level frame on restore, prompting an immediate camera initialization fix. Automated results do not certify independent comprehension.

**Rollback** — With explicit rollback authority open Firebase Hosting → the-human-variable → Release history and restore release **1798804085398000** (version **038f75eb4abd72f8**, v2.1.0, 3b97b47). Verify [all nine hashes](production-009.sha256), entry, gameplay and saves. Record the new release and UTC timestamp separately. The verified previous files and single-site configuration are retained locally under builds/shoulder/rollback and builds/shoulder/rollback.json. The two versions use isolated save keys.

## Historical production · PROMPT 009 · v2.1.0

The user explicitly superseded the competition freeze for this release only. The live URL is https://the-human-variable.web.app/ on Firebase project the-human-variable (944434674685). Only its default Hosting site changed. The separate thv-second-bell site and fallback were outside the target. Billing was disabled. No changes to gameplay or services.

Times below are the Hosting live channel’s releaseTime in UTC, independent of local clocks and Git timestamps.

| Live since (UTC) | Release | Hosting version | Web bundle | Source |
| --- | --- | --- | --- | --- |
| 2027-01-01T11:48:05.398Z | 1798804085398000 | 038f75eb4abd72f8 | v-1d395e3c92dbdd517bc4 | 3b97b47fe8e4d6cbce98e056c339635be1740109 |
| 2026-12-31T13:41:33.086Z | 1798724493086000 | 82aaada2dd39517e | v-558453594863b56f5ac4 | v1.0-rc |

The fresh tools/build-web export matched the retained tested 009 tree byte for byte. All nine HTTPS responses matched [the deployed SHA-256 manifest](production-009.sha256). The deployment used builds/prod009/local.json with a single site, the-human-variable, and only hosting:the-human-variable. The repository default firebase.json still points to the old competition snapshot. Do not use it to redeploy 009.

### Production verification

Baseline regression suite passed 19,503 checks. tests/009.gd covered 448 draft combinations and checkpoint reconstruction. tests/bell.gd completed 1,200 seeded histories across four verdicts. Hosted Chromium tests/009.cjs --independent loaded the opening, submitted the notebook and completed the post-credit ending at step 88 in 118.767 seconds of automated input. Cold menu 38.513 seconds, warm 2.527 seconds. Continue restored step 88. Chapter II replay started at step 22 without changing the campaign. Pause, resume and recovery of step 87 after corrupting a disposable primary slot passed. No human playtime claim.

### Rollback

With separate approval, open Firebase Hosting → the-human-variable → Release history. Roll back to release 1798724493086000 (version 82aaada2dd39517e) and verify the entry and [all seven prior files](production-rc.sha256). If Hosting history expires, this workspace retains the verified snapshot in builds/prod009/rollback, with its own explicit site configuration builds/prod009/rollback.json. Recheck hashes before using it. Record the new rollback event separately. The original submission and rollback timestamps are different events.

## Current release controls

The competition freeze ended as a constraint on the recorded 009 replacement. Preserve the RC, fallback and rollback archive. Previous approvals are spent. Obtain explicit authorization for the exact candidate and target before any publication, preview or rollback. Only static Firebase Hosting Spark, no login or payment to play. No billing changes, additional services, destructive operations or credentials in public files.

Verify the source commit and project/site identity. Record the previous release for recovery. Build fresh, test the versioned HTTP export in both browser families and compare every publishable byte to the tested manifest. Inspect public contents and headers. Stop on mismatch. Use only the expressly authorized Hosting site. Verify live access, hashes, cache behaviour, campaign, recovery and replay. Record actual Hosting UTC releaseTime, release and version IDs, bundle, source, tag, verification and rollback target. Never infer release time from a commit.

**Configuration hazard** — firebase.json points to builds/director/rc/ and firebase.bell.json targets thv-second-bell. Neither is a default production recipe. Verify a site-specific configuration and public directory before any approved release.

Target desktop Chromium and Firefox with WebGL 2, WebAssembly and keyboard and mouse. Windows is the development host. Use the default single-threaded Web preset and Compatibility renderer. Serve static files over HTTP locally and HTTPS after authorisation. No mandatory backend, paid resources or billing.

## Build and play locally

From the repository root in WSL Bash, use Godot Standard 4.8 stable, Python 3, curl and sha256sum. Set GODOT_BIN if the launcher finds multiple engines. The first build can download the 1.35 GB [official template archive](https://godotengine.org/download/archive/4.8-stable/), check its pinned digest and extract both matching no-thread templates under builds/002a/acquisition/templates/. These are local build inputs.

```bash
./tools/godot version
./tools/godot test
./tools/build-web
./tools/serve-web
```

Open http://127.0.0.1:8072/ and use the menu. Stop with Ctrl+C. Never launch the HTML from disk. For other ports use `python3 -m http.server 8080 --bind 127.0.0.1 --directory builds/preview` without simulated compression.

Set THV_PORT=8071 before ./tools/serve-web if port 8072 is occupied. Match THV_URL to that origin for browser tests. The build imports resources, exports into a staging directory and packages only the HTML, generated engine notices, runtime, worklets, WASM and PCK. Use the wrapper for release builds. The editor preset alone skips versioning. Keep the previous validated local backup directory until verification. Baseline source archives in builds/002a/ are local recovery aids. Extract into a separate directory for comparison.

## Cache and public contents

Inspect builds/preview/ on director-cut. Revalidate / and /index.html. A content digest names a shared v-* directory for all runtime files. The shell resolves files relative to that directory. Changed payloads get a new URL together. Serve these immutable files for one year. Keep service workers disabled. The shell also stores the versioned WASM and PCK in Cache Storage when available. The exact URL is the key. A successful new store prunes older payloads. Failed cache access falls back to HTTP. A storage-denied visit can repeat the full transfer. Refresh an old open tab if a release changed during loading.

Serve WASM as application/wasm and PCK as application/octet-stream. Keep source files uncompressed and let the server negotiate encoding. Never force Content-Encoding on raw bytes. The loopback server simulates gzip. Check the [actual Hosting headers](https://firebase.google.com/docs/hosting/full-config) and [cache behaviour](https://firebase.google.com/docs/hosting/manage-cache) before treating local transfer estimates as live costs.

Review every bundled resource, including PCK contents, licence notices and the optional test probe. All client data is recoverable. Exclude raw acquisitions, references, builds, tests, private files and tokens. Keep Firebase login state outside this repository. Check project identity, the default Hosting site, release history and [Spark usage](https://firebase.google.com/docs/hosting/usage-quotas-pricing) before release and after traffic. Estimate visits using measured bytes per visit including repeats. If quota is tight reduce transfer or defer release. Never upgrade billing.

## Deploy only with explicit user authorisation

Check the authenticated CLI and approved Spark project against the intended Hosting site. Inspect builds/preview/ and the actual configuration. Never run an unscoped deploy or use an older cached export.

Record CLI version, release ID, content directory, previous good release, time and live URL. Avoid deploying other services. No project credential belongs in a command, file or screenshot.

## Verified fallback

Firebase CLI 16.0.1 matched project number 944434674685 to the-human-variable. Billing was disabled. The 002B build v-10d8cade52ab1974e286 was released on 31 December 2026. Public HTML, WASM, PCK, JS and worklets matched local bytes. An anonymous 1080p Chrome visit entered, locked the pointer and ran without recorded errors. Source tag v0.2b-fallback points to de5e92d. Preserve builds/002b-fallback/ and the previous release in Hosting history. Roll back only with explicit authorisation. Use the Hosting console to select the prior release by date and verify its digest in the public base URL. Alternatively use the retained directory in a separate Hosting configuration targeting only that directory.

## Verify and roll back

1. From a fresh profile visit the exact live URL. Inspect status, content type, transfer encoding, cache headers and payload version for HTML, scripts, WASM and PCK. Confirm all files resolve over HTTPS and no resource returns an HTML fallback. Repeat with a warm cache. Check console and network errors.
2. Run the gameplay and accessibility checklist in TESTING.md on Chromium and Firefox. Record memory, download, timing, screenshots and results. Verify the hosted release before submitting its URL.
3. For a bad release pause submission. With explicit rollback authorisation select the previous verified version in Firebase Hosting release history and choose Roll back. Follow [Firebase release management](https://firebase.google.com/docs/hosting/manage-hosting-resources). If unavailable, restore the complete verified local directory and its matching firebase.json and obtain authorisation to redeploy it. Never mix individual files. Recheck fresh and returning clients and record the restored release.

## 31 December 2026 · final sprint

Hosting-only release 1798724493086000, version 82aaada2dd39517e, bundle v-558453594863b56f5ac4, source d038fbb tagged v1.0-rc. The public entry and all five runtime payloads matched the local export. The previous release is 1798723312892000, version a6d01b38950c1429, tagged v0.2b-fallback. For an authorised rollback use that exact release in Firebase Hosting history. Verify the fallback digest and fresh entry after rollback. No billing or competition submission changes.


## Historical 005A preview · permission spent

The separate director-cut preview channel was authorized for seven days.
It uses builds/preview.firebase.json beside builds/preview, with the
previous release excluded. The live entry then was v-558453594863b56f5ac4.
The preview was https://the-human-variable--director-cut-akzingkd.web.app/
The last checked release is 49ffe60efc7468b7, bundle v-e5f5003d3de96cb0997c.
All nine preview files matched local bytes. Firebase reported expiration
on 8 January 2027. No promotion, billing or changes to production.

## Historical 007 second site · no standing permission

Project the-human-variable, number 944434674685. The authenticated CLI reported billing disabled. The 007 procedure isolated thv-second-bell with firebase.bell.json and used tools/verify_bell.py for local and remote comparison. Its restriction on the default site was superseded by 009. See [007 handoff](PRODUCTION.md) for that site's history and the current release controls above for future work.
