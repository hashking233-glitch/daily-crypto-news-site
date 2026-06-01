# 每日Crypto新闻

Quartz 5 static site for publishing the Obsidian folder:

```text
C:\Users\32730\Documents\库吃库吃\每日Crypto新闻
```

Only this public news folder is synced into the site. The rest of the Obsidian vault is not published.

## Local Commands

Use Node.js 24+ and npm 11+.

```powershell
npm run sync
npm run build
```

The static output is generated into `public`.

## Cloudflare Pages

Recommended settings:

- Framework preset: `None`
- Build command: `npm run build`
- Build output directory: `public`
- Node version: `24`
- Production branch: `v5`

If Cloudflare assigns a different project URL, update `configuration.baseUrl` in `quartz.config.yaml`.
