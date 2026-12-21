# APK signing: migration to protected environments

Status: December 2026. This file holds only public information (certificate fingerprints, names of secrets). Never put keystores or passwords in the repo.

## Current keys

Both keys were generated locally on the owner's Windows PC: RSA 4096-bit, PKCS12, valid 10,000 days, each with its own passwords. The private keys and passwords exist only on that PC (and its backups) and in the GitHub environment secrets below.

| | Production | Beta |
|---|---|---|
| GitHub environment | `production` | `beta` |
| Allowed branch | `main` | `feature/mobile-redesign` |
| Application ID | `com.nonnorounet.doublerummy` | `com.nonnorounet.doublerummy.beta` |
| Gradle flavour | `prod` | `beta` |
| Workflow | `.github/workflows/build.yml` | `.github/workflows/beta.yml` |
| Release tag | `latest` | `beta` (pre-release) |
| Key alias | `doublerummy-release` | `doublerummy-beta` |
| Secrets | `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` | `BETA_KEYSTORE_BASE64`, `BETA_KEYSTORE_PASSWORD`, `BETA_KEY_ALIAS`, `BETA_KEY_PASSWORD` |
| Variable | `EXPECTED_CERT_SHA256` | `EXPECTED_CERT_SHA256` |

Certificate SHA-256 fingerprints:

- Production: `08:AE:86:60:A9:EA:EE:38:41:1D:45:B1:60:43:AC:5C:DB:7E:E0:0B:A2:39:B1:6D:37:BA:86:61:73:DE:10:90`
- Beta: `29:59:8D:D2:D8:4B:6A:C9:A0:0A:95:7B:44:0E:3B:61:60:4C:64:A7:B9:CB:60:FE:6E:21:DA:A3:BE:51:CD:91`

The beta app installs beside the production app (different application ID, name "Double Rummy Beta").

## Retired key: never use again

| | |
|---|---|
| Alias | `doublerummy` |
| Created | 8 December 2026, in a Claude cloud workspace |
| SHA-256 | `A3:16:76:FA:79:91:F9:42:96:FE:D7:F8:7D:C8:95:13:6B:05:12:96:76:ED:25:03:17:5E:6E:40:37:6C:F7:08` |
| Why retired | The keystore and its password were committed in `80b54df` and are still readable in git history, so anyone can sign with it. |

It was the only key generated in the cloud workspace (there was never a separate cloud beta key). It signed the first `latest` builds until secrets were introduced. No copy remains in the Claude workspace (checked 20 December 2026). Since anyone could sign with it, treat any APK carrying this fingerprint as untrusted.

Phones that installed an APK signed with the retired key can't update to builds signed with the production key: Android refuses an update signed by a different certificate. Uninstall Double Rummy once, then install the new `latest` APK.

## How the workflows protect the keys

- Signing secrets exist only as **environment** secrets. A job sees them only if it names that environment, and GitHub lets the job run only from that environment's allowed branch. A workflow edited on another branch cannot reach the production secrets.
- `beta.yml` fails if production secret names (`KEYSTORE_BASE64`, `KEY_PASSWORD`) are readable from the beta job. That would mean repository-level copies still exist.
- Before building, `.github/scripts/verify-cert.sh keystore` checks the decoded keystore's certificate against `EXPECTED_CERT_SHA256`. After building, `verify-cert.sh apk` runs `apksigner verify`, requires v2 signing and exactly one signer, and checks the certificate fingerprint again. Fingerprints are compared after removing colons and spaces and lower-casing. A missing, malformed or different fingerprint fails the run, so nothing is published.
- The keystore is written to the runner's temp folder with `umask 077` and deleted in an `always()` step.
- The release job has no signing secrets. Before publishing, it checks that the downloaded APK's SHA-256 equals the hash the build job recorded after verification.
- Every third-party action is pinned to a full commit SHA, with the version in a comment. The top level of every workflow has `permissions: {}`. Each job asks only for what it needs: `contents: read` to build, `contents: write` only to publish a release, and `pages`/`id-token` only for the Pages deploy.
- Workflows run on `push` and `workflow_dispatch` only, never on pull requests from forks.

## Storage and cost

- APK artifacts are kept 1 day (`retention-days: 1`, uncompressed, about 2 MB) and only used to pass the APK from the build job to the release job. The Pages artifact is also kept 1 day.
- Releases (`latest`, `beta`) replace themselves each build, and release files don't count toward Actions storage.
- `setup-gradle` saves its cache only from the test job on the default branch, and the signing jobs only read it. GitHub's Actions cache (10 GB per repo, oldest entries evicted) isn't billed by default.
- `cleanup-artifacts.yml` can be run from the Actions tab to delete every artifact from older commits.
- Public repositories get Actions minutes and storage free. A private repository on the free plan gets 2,000 minutes and 500 MB of storage a month; one build is a few minutes.

## To rotate a key later

1. Generate the new PKCS12 key locally, then base64-encode it: `certutil -encode` on Windows, or `base64 -w0`.
2. Replace that environment's four secrets and its `EXPECTED_CERT_SHA256` variable.
3. Update the fingerprint in this file and in `HANDOFF.md`.
4. Testers must uninstall and reinstall, because Android ties updates to the signing certificate (unless key rotation with APK Signature Scheme v3.1 is set up).
