import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import type { AddressInfo } from 'node:net';
import { buildEtag, createStaticHandler, getCacheControl, getMimeType, parseRangeHeader, resolveSafePath } from '../lib/static-server.ts';

const ROOT_DIR = path.resolve(process.cwd());

test('getMimeType returns required MIME types for PS4 host assets', () => {
  assert.equal(getMimeType('index.html'), 'text/html; charset=utf-8');
  assert.equal(getMimeType('style.css'), 'text/css; charset=utf-8');
  assert.equal(getMimeType('g2all/700/alert.js'), 'application/javascript; charset=utf-8');
  assert.equal(getMimeType('g2all/700/module.mjs'), 'application/javascript; charset=utf-8');
  assert.equal(getMimeType('g2all/700.manifest'), 'text/cache-manifest; charset=utf-8');
  assert.equal(getMimeType('g2all/goldhen_2.4b19.3.bin'), 'application/octet-stream');
  assert.equal(getMimeType('g2all/700/kpatch/700.elf'), 'application/octet-stream');
  assert.equal(getMimeType('1405/f.ttf'), 'font/ttf');
  assert.equal(getMimeType('tanin-logo.png'), 'image/png');
  assert.equal(getMimeType('IMG.JPG'), 'image/jpeg');
});

test('getCacheControl distinguishes media/binaries from HTML, JS, CSS, and manifests', () => {
  assert.equal(getCacheControl('tanin-logo.png'), 'public, max-age=3600');
  assert.equal(getCacheControl('g2all/goldhen_2.4b19.3.bin'), 'public, max-age=3600');
  assert.equal(getCacheControl('1405/f.ttf'), 'public, max-age=3600');
  assert.equal(getCacheControl('index.html'), 'no-cache');
  assert.equal(getCacheControl('style.css'), 'no-cache');
  assert.equal(getCacheControl('505/cache.manifest'), 'no-cache');
});

test('buildEtag produces stable weak ETags from stat size and mtimeMs', () => {
  const etag = buildEtag({ size: 1024, mtimeMs: 1700000000123.9 } as any);
  assert.equal(etag, 'W/"1024-1700000000123"');
});

test('parseRangeHeader handles byte ranges and rejects invalid ranges', () => {
  assert.deepEqual(parseRangeHeader('bytes=0-1023', 2048), { start: 0, end: 1023 });
  assert.deepEqual(parseRangeHeader('bytes=100-', 2048), { start: 100, end: 2047 });
  assert.deepEqual(parseRangeHeader('bytes=-512', 2048), { start: 1536, end: 2047 });
  assert.equal(parseRangeHeader('bytes=5000-6000', 2048), 'invalid');
  assert.equal(parseRangeHeader('items=0-5', 2048), 'invalid');
  assert.equal(parseRangeHeader(undefined, 2048), null);
});

test('resolveSafePath allows valid paths and blocks traversal or malformed URIs', () => {
  assert.equal(resolveSafePath(ROOT_DIR, '/'), ROOT_DIR);
  assert.equal(resolveSafePath(ROOT_DIR, '/g2all/index.html'), path.join(ROOT_DIR, 'g2all', 'index.html'));
  assert.equal(resolveSafePath(ROOT_DIR, '/505/cache.manifest'), path.join(ROOT_DIR, '505', 'cache.manifest'));
  assert.equal(resolveSafePath(ROOT_DIR, '/../etc/passwd'), null);
  assert.equal(resolveSafePath(ROOT_DIR, '/%2e%2e/etc/passwd'), null);
  assert.equal(resolveSafePath(ROOT_DIR, '/%E0%A4%A'), null);
  assert.equal(resolveSafePath(ROOT_DIR, '/index.html\0.txt'), null);
});

async function withServer(fn: (baseUrl: string) => Promise<void>): Promise<void> {
  const server = http.createServer(createStaticHandler(ROOT_DIR));
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  const address = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${address.port}`;
  try {
    await fn(baseUrl);
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
      server.closeAllConnections();
    });
  }
}

test('static handler serves root, assets, manifests, binaries, video ranges, ETags/304, directory redirects, and 404/403', async () => {
  await withServer(async (baseUrl) => {
    const rootRes = await fetch(`${baseUrl}/`);
    assert.equal(rootRes.status, 200);
    assert.equal(rootRes.headers.get('content-type'), 'text/html; charset=utf-8');
    assert.equal(rootRes.headers.get('cache-control'), 'no-cache');
    assert.ok(rootRes.headers.get('etag'));
    const rootHtml = await rootRes.text();
    assert.match(rootHtml, /PS4\s+Exploit Host by TANIN/);

    const cssRes = await fetch(`${baseUrl}/style.css`);
    assert.equal(cssRes.status, 200);
    assert.equal(cssRes.headers.get('content-type'), 'text/css; charset=utf-8');
    assert.equal(cssRes.headers.get('cache-control'), 'no-cache');

    const manifestRes = await fetch(`${baseUrl}/g2all/700.manifest`);
    assert.equal(manifestRes.status, 200);
    assert.equal(manifestRes.headers.get('content-type'), 'text/cache-manifest; charset=utf-8');

    const jsRes = await fetch(`${baseUrl}/g2all/700/alert.js`);
    assert.equal(jsRes.status, 200);
    assert.equal(jsRes.headers.get('content-type'), 'application/javascript; charset=utf-8');

    const bgRes = await fetch(`${baseUrl}/tanin-logo.png`);
    assert.equal(bgRes.status, 200);
    assert.equal(bgRes.headers.get('content-type'), 'image/png');
    assert.equal(bgRes.headers.get('cache-control'), 'public, max-age=3600');
    const bgEtag = bgRes.headers.get('etag');
    assert.ok(bgEtag);

    const conditionalRes = await fetch(`${baseUrl}/tanin-logo.png`, {
      headers: { 'If-None-Match': bgEtag },
    });
    assert.equal(conditionalRes.status, 304);
    assert.equal(conditionalRes.headers.get('etag'), bgEtag);

    const binRangeRes = await fetch(`${baseUrl}/g2all/goldhen_2.4b19.3.bin`, {
      headers: { Range: 'bytes=0-1023' },
    });
    assert.equal(binRangeRes.status, 206);
    assert.equal(binRangeRes.headers.get('content-type'), 'application/octet-stream');
    assert.equal(binRangeRes.headers.get('content-length'), '1024');
    assert.equal(binRangeRes.headers.get('cache-control'), 'public, max-age=3600');

    const binRes = await fetch(`${baseUrl}/g2all/goldhen_2.4b19.3.bin`, { method: 'HEAD' });
    assert.equal(binRes.status, 200);
    assert.equal(binRes.headers.get('content-type'), 'application/octet-stream');
    assert.equal(binRes.headers.get('cache-control'), 'public, max-age=3600');
    assert.ok(Number(binRes.headers.get('content-length')) > 0);

    const dirRedirectRes = await fetch(`${baseUrl}/505`, { redirect: 'manual' });
    assert.equal(dirRedirectRes.status, 301);
    assert.equal(dirRedirectRes.headers.get('location'), '/505/');

    const subHostRes = await fetch(`${baseUrl}/505/`);
    assert.equal(subHostRes.status, 200);
    assert.equal(subHostRes.headers.get('content-type'), 'text/html; charset=utf-8');

    const host1404Res = await fetch(`${baseUrl}/1404/`);
    assert.equal(host1404Res.status, 200);
    assert.equal(host1404Res.headers.get('content-type'), 'text/html; charset=utf-8');

    const host1405Res = await fetch(`${baseUrl}/1405/`);
    assert.equal(host1405Res.status, 200);
    assert.equal(host1405Res.headers.get('content-type'), 'text/html; charset=utf-8');

    const font1405Res = await fetch(`${baseUrl}/1405/f.ttf`, { method: 'HEAD' });
    assert.equal(font1405Res.status, 200);
    assert.equal(font1405Res.headers.get('content-type'), 'font/ttf');
    assert.equal(font1405Res.headers.get('cache-control'), 'public, max-age=3600');

    const missingRes = await fetch(`${baseUrl}/does-not-exist-12345`);
    assert.equal(missingRes.status, 404);

    const port = Number(new URL(baseUrl).port);
    const traversalStatus = await new Promise<number>((resolve, reject) => {
      http
        .get({ hostname: '127.0.0.1', port, path: '/%2e%2e/etc/passwd' }, (res) => {
          res.resume();
          resolve(res.statusCode ?? 0);
        })
        .on('error', reject);
    });
    assert.equal(traversalStatus, 404);

    const malformedStatus = await new Promise<number>((resolve, reject) => {
      http
        .get({ hostname: '127.0.0.1', port, path: '/%E0%A4%A' }, (res) => {
          res.resume();
          resolve(res.statusCode ?? 0);
        })
        .on('error', reject);
    });
    assert.equal(malformedStatus, 403);
  });
});

test('all offline manifests list existing local assets and lightweight tanin-logo.png without video scripts', () => {
  const manifests = [
    '505/cache.manifest',
    '672/cache.manifest',
    '672goldhen/cache.manifest',
    '900goldhen/cache.manifest',
    '900v3/cache.manifest',
    'g2all/505.manifest',
    'g2all/700.manifest',
    'g2all/wobkot.manifest',
  ];
  for (const manifestRel of manifests) {
    const manifestPath = path.join(ROOT_DIR, manifestRel);
    const manifestDir = path.dirname(manifestPath);
    const content = fs.readFileSync(manifestPath, 'utf8');
    if (manifestRel.startsWith('g2all/')) {
      assert.match(content, /^tanin-logo\.png$/m);
      assert.match(content, /^style\.css$/m);
    } else {
      assert.match(content, /\.\.\/tanin-logo\.png/);
      assert.match(content, /\.\.\/style\.css/);
    }
    assert.doesNotMatch(content, /bg-video|aistudio|\.(mp4|webm|gif)\b/i);
    let inNetwork = false;
    for (const rawLine of content.split(/\r?\n/)) {
      const line = rawLine.trim();
      if (!line || line.startsWith('#') || line === 'CACHE MANIFEST' || line === 'CACHE:') {
        inNetwork = false;
        continue;
      }
      if (line === 'NETWORK:' || line === 'FALLBACK:') {
        inNetwork = true;
        continue;
      }
      if (inNetwork || line === '*') continue;
      const cleanRel = line.split('?')[0].replace(/\\/g, '/');
      const resolved = path.resolve(manifestDir, cleanRel);
    assert.ok(fs.existsSync(resolved), `Missing manifest asset: ${manifestRel} -> ${line}`);
    }
  }
});

test('isolated 1404 and 1405 manifests list existing local assets without backslashes', () => {
  for (const manifestRel of ['1404/Cache.manifest', '1405/Cache.manifest']) {
    const manifestPath = path.join(ROOT_DIR, manifestRel);
    const manifestDir = path.dirname(manifestPath);
    const content = fs.readFileSync(manifestPath, 'utf8');
    assert.doesNotMatch(content, /\\/);
    let inNetwork = false;
    for (const rawLine of content.split(/\r?\n/)) {
      const line = rawLine.trim();
      if (!line || line.startsWith('#') || line === 'CACHE MANIFEST' || line === 'CACHE:') {
        inNetwork = false;
        continue;
      }
      if (line === 'NETWORK:' || line === 'FALLBACK:') {
        inNetwork = true;
        continue;
      }
      if (inNetwork || line === '*') continue;
      const cleanRel = line.split('?')[0];
      const resolved = path.resolve(manifestDir, cleanRel);
      assert.ok(fs.existsSync(resolved), `Missing manifest asset: ${manifestRel} -> ${line}`);
    }
  }
});
