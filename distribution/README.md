# Publishing the Forever beta

Author: **Bruno Wellick**. The current project logo is original fantasy branding generated with OpenAI image_gen; its provenance and MIT license are recorded in [ARTWORK.md](ARTWORK.md). Blizzard specialization artwork is referenced from the client and is not redistributed.

`project.json` records actual publication IDs and URLs. Null values mean that the service has not assigned or confirmed them. Preparation alone is not publication or approval.

## Build

Run from the repository root:

```sh
python3 tools/check.py --lua luajit
python3 tools/package.py
```

The main ZIP has one `RetailSpecIconsForever` folder. Publish the release as **Beta / prerelease** while in-game rendering and taint checks are pending. Keep the optional BG example separate from the main download.

## GitHub and WowUp

Create a GitHub release for the version in the TOC and upload these three files together:

- `dist/RetailSpecIconsForever-0.2.1-forever.zip`
- `dist/release.json`
- `dist/SHA256SUMS`

`release.json` is a separate release asset. It declares flavor `forever`, interface `16001`, `nolib: false` and the exact ZIP filename. A future release must regenerate it with the new version.

In WowUp, select the Forever installation and use **Get Addons → Install from URL** with the published GitHub **repository URL**. If a stable release also exists, select the Beta channel to receive this prerelease. A direct ZIP URL does not provide repository-based update tracking. WowUp Hub search indexing is separate and must not be claimed without checking it.

Reference: [WowUp Hub documentation](https://wowup.io/guide/wowup/hub). GitHub provider requirements were checked against WowUp 2.25.5, commit `2edf395096d8e1780f6deeec9a47b2ab5fd9c745`.

## CurseForge

The 0.2.1 beta was accepted by the official author upload API: project **1843216**, file **9939214**, Forever 1.60.1 game-version ID **17053**. The uploaded ZIP matches the GitHub release byte for byte. See [the submission record](curseforge-submission.json). Approval and public availability have not been independently verified; check the project and its Files tab in the [Author Portal](https://authors.curseforge.com/). No public slug or download URL is inferred from the upload response.

Use the signed-in author dashboard to create a World of Warcraft Addons project with the title, English summary and MIT license in `project.json`, the English description in `project-description.md`, and the square `logo-fantasy.png` avatar (1254×1254, exceeding the 400×400 minimum).

Upload the main ZIP with `changelog.md`, select **Beta** and the actual **Forever 1.60.1** game version offered by the service, and submit for moderation. Enable third-party distribution if offered so compatible managers may obtain it. Record the assigned project ID and public URLs only after creation. Add `X-Curse-Project-ID` to the TOC only when the real project ID exists.

The authenticated upload API can list real game-version IDs at `https://wow.curseforge.com/api/game/versions`. The interface number `16001` and Forever version-type ID `88568` are **not upload game-version IDs**. Never invent or substitute one. An author upload token is private; do not commit it or include it in chat or packages.

Uploading a file is distinct from moderation approval and public availability. Verify the public download before marking the project published.

References: [project creation](https://support.curseforge.com/support/solutions/articles/9000197241-creating-and-submitting-a-project), [file types](https://support.curseforge.com/support/solutions/articles/9000197242-file-project-types-and-additional-fields), [upload API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api), [distribution toggle](https://support.curseforge.com/support/solutions/articles/9000207877-project-distribution-toggle).
