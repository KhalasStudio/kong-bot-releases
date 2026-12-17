# Kong Bot downloads

Files the Kong Bot app downloads. Each one is pinned by its SHA-256 digest in the app, so a changed file is refused.

## Browser engine for Windows

`browser-engine/windows-1/agent-browser-win32-x64.exe`

- agent-browser 0.36.0 by Vercel, with the Windows start-up fix from
  [vercel-labs/agent-browser#1781](https://github.com/vercel-labs/agent-browser/pull/1781).
- Licensed under the Apache License 2.0: see `agent-browser-LICENSE.txt` and the axe-core notices beside it.
- SHA-256 `33bee834f6a6072ec8688b0914726e0262874d758f69f27e8baf7eaac6b5ed15`, 13,806,080 bytes.

## Live files

Kong Bot installs download these about once an hour. They are copied here from the main branch of Kong Bot's source
repository by its **Publish live files** workflow, after the same checks CI runs; edit them there, not here.

- `announcements/announcements.json`: the cards the app can show (`docs/announcements.md` in the source repository).
- `model-manifest/model-manifest.json`: the models each engine offers, with their prices.
