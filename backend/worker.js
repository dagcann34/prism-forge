/**
 * PRISM FORGE — Edge Backend API (Cloudflare Workers + KV, Free Tier Ready)
 *
 * Endpoints consumed by `HttpPrismBackendService` (`--dart-define=PRISM_API_BASE_URL=...`):
 *   GET  /v1/health
 *   GET  /v1/config
 *   POST /v1/leaderboard/weekly   { weekKey, playerId, name, points }
 *   GET  /v1/saves/:playerId
 *   POST /v1/saves/:playerId      { save }
 *   POST /v1/events               { event, ts, props }
 *
 * Deploy free (100,000 req/day on Cloudflare Free Tier):
 *   cd backend && npx wrangler kv namespace create PRISM_KV && npx wrangler deploy
 */

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Accept',
  'Content-Type': 'application/json; charset=utf-8',
};

const DEFAULT_CONFIG = {
  schemaVersion: 1,
  minRecommendedVersion: '1.1.0',
  shardMultiplier: 2,
  interstitialCooldownSeconds: 180,
  featuredSkinId: 'cosmicPrism',
  eventBannerTr: '🎉 LANSMANA ÖZEL: 2×💎 KRİSTAL ETKİNLİĞİ AKTİF!',
  eventBannerEn: '🎉 LAUNCH EVENT: 2×💎 DOUBLE SHARDS ACTIVE!',
  weeklyLeagueEnabled: true,
};

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: CORS_HEADERS });
}

function sanitizeId(raw) {
  return String(raw || '').replace(/[^a-zA-Z0-9_-]/g, '').slice(0, 48);
}

function sanitizeName(raw) {
  const clean = String(raw || 'PrismPlayer').replace(/[^\p{L}\p{N}_ .-]/gu, '').trim();
  return (clean || 'PrismPlayer').slice(0, 20);
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, '') || '/';
    const kv = env && env.PRISM_KV ? env.PRISM_KV : null;

    if (request.method === 'GET' && path === '/v1/health') {
      return jsonResponse({ ok: true, service: 'prism-forge-edge', kvBound: Boolean(kv) });
    }

    if (request.method === 'GET' && path === '/v1/config') {
      if (kv) {
        const stored = await kv.get('config:liveops', 'json');
        if (stored) return jsonResponse(stored);
      }
      return jsonResponse(DEFAULT_CONFIG);
    }

    if (request.method === 'POST' && path === '/v1/leaderboard/weekly') {
      let body;
      try {
        body = await request.json();
      } catch (_) {
        return jsonResponse({ error: 'invalid_json' }, 400);
      }
      const weekKey = sanitizeId(body.weekKey);
      const playerId = sanitizeId(body.playerId);
      const name = sanitizeName(body.name);
      const points = Math.max(0, Math.min(5000000, Math.floor(Number(body.points) || 0)));
      if (!weekKey || !playerId) {
        return jsonResponse({ error: 'missing_week_or_player' }, 400);
      }

      const kvKey = `league:${weekKey}`;
      let board = kv ? (await kv.get(kvKey, 'json')) || [] : [];
      if (!Array.isArray(board)) board = [];

      const map = new Map();
      for (const row of board) {
        if (row && row.playerId) map.set(row.playerId, row);
      }
      const prev = map.get(playerId);
      map.set(playerId, {
        playerId,
        name,
        points: Math.max(points, prev ? Number(prev.points) || 0 : 0),
        updatedAt: Date.now(),
      });

      const top50 = Array.from(map.values())
        .sort((a, b) => b.points - a.points)
        .slice(0, 50)
        .map((e, i) => ({ rank: i + 1, playerId: e.playerId, name: e.name, points: e.points }));

      if (kv) {
        await kv.put(kvKey, JSON.stringify(top50), { expirationTtl: 60 * 60 * 24 * 30 });
      }
      return jsonResponse({ weekKey, entries: top50.slice(0, 20) });
    }

    if (path.startsWith('/v1/saves/')) {
      const playerId = sanitizeId(path.slice('/v1/saves/'.length));
      if (!playerId) return jsonResponse({ error: 'invalid_player_id' }, 400);
      const kvKey = `save:${playerId}`;

      if (request.method === 'GET') {
        const save = kv ? await kv.get(kvKey, 'json') : null;
        return jsonResponse({ playerId, save: save || null });
      }
      if (request.method === 'POST') {
        let body;
        try {
          body = await request.json();
        } catch (_) {
          return jsonResponse({ error: 'invalid_json' }, 400);
        }
        if (!body || typeof body.save !== 'object' || body.save === null) {
          return jsonResponse({ error: 'missing_save' }, 400);
        }
        const serialized = JSON.stringify(body.save);
        if (serialized.length > 65536) {
          return jsonResponse({ error: 'payload_too_large' }, 413);
        }
        if (kv) {
          await kv.put(kvKey, serialized, { expirationTtl: 60 * 60 * 24 * 365 });
        }
        return jsonResponse({ ok: true, playerId, bytes: serialized.length });
      }
    }

    if (request.method === 'POST' && path === '/v1/events') {
      let body;
      try {
        body = await request.json();
      } catch (_) {
        return jsonResponse({ error: 'invalid_json' }, 400);
      }
      const ev = sanitizeId(body.event);
      if (!ev) return jsonResponse({ error: 'missing_event' }, 400);
      if (kv) {
        const day = new Date().toISOString().slice(0, 10);
        const key = `metrics:${day}:${ev}`;
        const cur = Number((await kv.get(key)) || '0');
        await kv.put(key, String(cur + 1), { expirationTtl: 60 * 60 * 24 * 90 });
      }
      return jsonResponse({ ok: true });
    }

    return jsonResponse({ error: 'not_found' }, 404);
  },
};
