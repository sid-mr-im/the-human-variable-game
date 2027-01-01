# Browser release runbook

**Competition freeze** — The submitted site is frozen at v1.0-rc (d038fbb). Do not deploy, roll back, replace or change the public site while judging is open. This overrides prior release authorisations. On director-cut, ./tools/build-web packages into builds/preview/ and ./tools/serve-web serves only http://127.0.0.1:8072/ by default. Keep THV_URL on this separate preview origin. Firebase configuration points only to the retained RC snapshot in builds/director/rc/, outside the preview. Use a dedicated preview config with builds/preview and the existing headers. Only a separate preview channel is authorised. Never use firebase deploy or promote a channel. The release instructions below are historical until review ends and release is authorised.

Target desktop Chromium and Firefox with WebGL 2, WebAssembly and keyboard and mouse. Windows is the development host. Use the default single-threaded Web preset and Compatibility renderer. Serve static files over HTTP locally and HTTPS after authorisation. No mandatory backend, paid resources or billing.

## Build and play locally

From the repository root in WSL Bash, use Godot Standard 4.8 stable, Python 3, curl and sha256sum. Set GODOT_BIN if the launcher finds multiple engines. The first build can download the 1.35 GB [official template archive](https://godotengine.org/download/archive/4.8-stable/), check its pinned digest and extract both matching no-thread templates under builds/002a/acquisition/templates/. These are local build inputs.

```bash
./tools/godot version
./tools/godot test
./tools/build-web
./tools/serve-web
```

Open http://127.0.0.1:8070/ and click Enter terrace. Stop with Ctrl+C. Never launch the HTML from disk. For other ports use `python3 -m http.server 8080 --bind 127.0.0.1 --directory builds/web` without simulated compression.

Set THV_PORT=8071 before ./tools/serve-web if port 8070 is occupied. Match THV_URL to that origin for browser tests. The build imports resources, exports into a staging directory and packages only the HTML, generated engine notices, runtime, worklets, WASM and PCK. Use the wrapper for release builds. The editor preset alone skips versioning. Keep the previous builds/web-backup-* directory until verification. Baseline source archives in builds/002a/ are local recovery aids. Extract into a separate directory for comparison.

## Cache and public contents

firebase.json points solely at builds/web. Revalidate / and /index.html. A content digest names a shared v-* directory for all runtime files. The shell resolves files relative to that directory. Changed payloads get a new URL together. Serve these immutable files for one year. Keep service workers disabled. The shell also stores the versioned WASM and PCK in Cache Storage when available. The exact URL is the key. A successful new store prunes older payloads. Failed cache access falls back to HTTP. A storage-denied visit can repeat the full transfer. Refresh an old open tab if a release changed during loading.

Serve WASM as application/wasm and PCK as application/octet-stream. Keep source files uncompressed and let the server negotiate encoding. Never force Content-Encoding on raw bytes. The loopback server simulates gzip. Check the [actual Hosting headers](https://firebase.google.com/docs/hosting/full-config) and [cache behaviour](https://firebase.google.com/docs/hosting/manage-cache) before treating local transfer estimates as live costs.

Review every bundled resource, including PCK contents, licence notices and the optional test probe. All client data is recoverable. Exclude raw acquisitions, references, builds, tests, private files and tokens. Keep Firebase login state outside this repository. Check project identity, the default Hosting site, release history and [Spark usage](https://firebase.google.com/docs/hosting/usage-quotas-pricing) before release and after traffic. Estimate visits using measured bytes per visit including repeats. If quota is tight reduce transfer or defer release. Never upgrade billing.

## Deploy only with explicit user authorisation

The final sprint authorises Hosting only on the-human-variable, project number 944434674685. Use an authenticated Firebase CLI and an existing approved Spark project. Set FIREBASE_PROJECT_ID locally to the confirmed project ID. Inspect the target before executing the final command. Stop on an unexpected site, billing request or failed acceptance check.

```bash
firebase --version
firebase hosting:sites:list --project "${FIREBASE_PROJECT_ID:?Set the approved Spark project ID}"
find builds/web -type f -print
firebase deploy --only hosting --project "${FIREBASE_PROJECT_ID:?Set the approved Spark project ID}"
```

Record CLI version, release ID, content directory, previous good release, time and live URL. Avoid deploying other services. No project credential belongs in a command, file or screenshot.

## Verified fallback

Firebase CLI 16.0.1 matched project number 944434674685 to the-human-variable. Billing was disabled. The 002B build v-10d8cade52ab1974e286 was released on 31 December 2026. Public HTML, WASM, PCK, JS and worklets matched local bytes. An anonymous 1080p Chrome visit entered, locked the pointer and ran without recorded errors. Source tag v0.2b-fallback points to de5e92d. Preserve builds/002b-fallback/ and the previous release in Hosting history. Roll back only with explicit authorisation. Use the Hosting console to select the prior release by date and verify its digest in the public base URL. Alternatively use the retained directory in a separate Hosting configuration targeting only that directory.

## Verify and roll back

1. From a fresh profile visit the exact live URL. Inspect status, content type, transfer encoding, cache headers and payload version for HTML, scripts, WASM and PCK. Confirm all files resolve over HTTPS and no resource returns an HTML fallback. Repeat with a warm cache. Check console and network errors.
2. Run the gameplay and accessibility checklist in TESTING.md on Chromium and Firefox. Record memory, download, timing, screenshots and results. Verify the hosted release before submitting its URL.
3. For a bad release pause submission. With explicit rollback authorisation select the previous verified version in Firebase Hosting release history and choose Roll back. Follow [Firebase release management](https://firebase.google.com/docs/hosting/manage-hosting-resources). If unavailable, restore the complete verified local directory and its matching firebase.json and obtain authorisation to redeploy it. Never mix individual files. Recheck fresh and returning clients and record the restored release.

## 31 December 2026 · final sprint

Hosting-only release 1798724493086000, version 82aaada2dd39517e, bundle v-558453594863b56f5ac4, source d038fbb tagged v1.0-rc. The public entry and all five runtime payloads matched the local export. The previous release is 1798723312892000, version a6d01b38950c1429, tagged v0.2b-fallback. For an authorised rollback use that exact release in Firebase Hosting history. Verify the fallback digest and fresh entry after rollback. No billing or competition submission changes.


## Director’s Cut · 005A

The separate director-cut preview channel is authorised for seven days.
It uses builds/preview.firebase.json beside builds/preview, with the
previous release excluded. The live entry remains v-558453594863b56f5ac4.
The preview is https://the-human-variable--director-cut-akzingkd.web.app/
The last checked release is 49ffe60efc7468b7, bundle v-e5f5003d3de96cb0997c.
All nine preview files matched local bytes. Firebase reported expiration
on 8 January 2027. No promotion, billing or changes to production.

## 007 · Permanent Director’s Cut

Project the-human-variable, number 944434674685. Authenticated Firebase CLI billing check returned disabled. The new site ID is thv-second-bell. Only firebase.bell.json is appropriate. The project’s default Hosting site and its prior releases are competition records and must not be touched. The earlier default deploy examples do not apply here.

After Godot export, separate browser validation and approval of this exact candidate, run python3 tools/verify_bell.py --frozen before using firebase deploy --config firebase.bell.json --project the-human-variable --only hosting:thv-second-bell. Compare every served file afterwards with python3 tools/verify_bell.py --remote. Verify the remote game separately. The local server on 8072 serves builds/preview, not a copy of the live competition package. See [handoff](PRODUCTION.md) for rollback.
