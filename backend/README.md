# PRISM FORGE — Zero-Cost LiveOps & Edge Backend

PRISM FORGE ships with a **two-tier backend architecture** that works immediately on Day 1 at **\$0/month**:

## Tier 1 — Live Immediately (Zero Setup Required)
- **GitHub Pages LiveOps Remote Config:** [`site/remote-config.json`](../site/remote-config.json) is automatically published to:
  `https://dagcann34.github.io/prism-forge/remote-config.json`
- Edit `shardMultiplier`, `eventBannerTr`, `eventBannerEn`, or `interstitialCooldownSeconds` directly on GitHub to run live weekend **2×💎 Shard Events** without releasing a store update!
- **Cross-Device Save Backup (`PF1-...` Transfer Codes):** Built into the game with checksum verification and lossless CRDT merge — works across iOS & Android with zero account signup.

## Tier 2 — Optional Global Leaderboard & Cloud Save API (Cloudflare Workers Free Tier)
Deploy [`worker.js`](worker.js) to Cloudflare Workers (**100,000 requests/day free**, global edge <50ms):

```bash
cd backend
npx wrangler login
npx wrangler kv namespace create PRISM_KV
# Paste the returned id into wrangler.toml under [[kv_namespaces]]
npx wrangler deploy
```

Then pass your deployed Worker URL to Flutter release builds (or GitHub Actions Secrets as `PRISM_API_BASE_URL`):

```bash
flutter build appbundle --release \
  --dart-define=PRISM_API_BASE_URL=https://prism-forge-api.<your-subdomain>.workers.dev
```
