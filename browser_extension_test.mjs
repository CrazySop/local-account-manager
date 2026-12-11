import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {siteOrigin} from './browser_extension/protocol.mjs';

test('manifest pins the expected extension ID and requests only click-time tab access and loopback', () => {
  const m = JSON.parse(readFileSync(new URL('./browser_extension/manifest.json', import.meta.url)));
  const id = createHash('sha256').update(Buffer.from(m.key, 'base64')).digest('hex').slice(0, 32)
    .replace(/./g, n => String.fromCharCode(97 + parseInt(n, 16)));
  assert.equal(id, 'glcgdojepbmoappobeecpjigbijfglcm');
  assert.deepEqual(m.permissions, ['activeTab','scripting','storage']);
  assert.deepEqual(m.host_permissions, ['http://127.0.0.1/*']);
  assert.equal(m.content_scripts, undefined);
  assert.equal(m.externally_connectable, undefined);
});
test('tab origins reject HTTP and credentials and keep non-default ports distinct', () => {
  assert.equal(siteOrigin('https://EXAMPLE.test:443/login'), 'https://example.test');
  assert.equal(siteOrigin('https://example.test:4433/'), 'https://example.test:4433');
  for (const raw of ['http://example.test','file:///fixture','https://user@example.test/']) {
    assert.throws(() => siteOrigin(raw));
  }
});
