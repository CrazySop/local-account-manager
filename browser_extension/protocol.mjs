const utf8 = new TextEncoder();
const text = new TextDecoder('utf-8', {fatal: true});
const un64 = value => Uint8Array.from(atob(value), ch => ch.charCodeAt(0));
function b64(bytes) {
  let raw = '';
  for (let i = 0; i < bytes.length; i += 8192) raw += String.fromCharCode(...bytes.subarray(i, i + 8192));
  return btoa(raw);
}

export function siteOrigin(raw) {
  const url = new URL(raw);
  if (url.protocol !== 'https:' || url.username || url.password || !/^[a-z0-9.-]+$/i.test(url.hostname)) {
    throw Error('site');
  }
  return url.origin;
}

export async function exchange(code, command) {
  const parts = /^([1-9]\d{0,4})\.([A-Za-z0-9_-]{43})$/.exec(code);
  if (!parts || Number(parts[1]) > 65535) throw Error('pair');
  const bytes = un64(parts[2].replaceAll('-', '+').replaceAll('_', '/') + '=');
  const key = await crypto.subtle.importKey('raw', bytes, 'AES-GCM', false, ['encrypt', 'decrypt']);
  bytes.fill(0);
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const n = b64(iv);
  const plain = utf8.encode(JSON.stringify(command));
  let encrypted;
  try {
    encrypted = await crypto.subtle.encrypt({name: 'AES-GCM', iv, additionalData: utf8.encode('lam/1/request')}, key, plain);
  } finally { plain.fill(0); }
  const response = await fetch(`http://127.0.0.1:${parts[1]}/v1/browser`, {
    method: 'POST', headers: {'Content-Type': 'application/json'}, credentials: 'omit', cache: 'no-store',
    redirect: 'error', referrerPolicy: 'no-referrer', signal: AbortSignal.timeout(7000),
    body: JSON.stringify({n, box: b64(new Uint8Array(encrypted))}),
  });
  if (!response.ok) throw Error(response.status === 429 ? 'busy' : 'pair');
  const reader = response.body.getReader();
  const chunks = [];
  let size = 0;
  for (;;) {
    const {value, done} = await reader.read();
    if (done) break;
    size += value.length;
    if (size > 1024 * 1024) { await reader.cancel(); throw Error('pair'); }
    chunks.push(value);
  }
  const packet = JSON.parse(await new Blob(chunks).text());
  const replyIv = un64(packet.n);
  if (replyIv.length !== 12) throw Error('pair');
  const reply = new Uint8Array(await crypto.subtle.decrypt({
    name: 'AES-GCM', iv: replyIv, additionalData: utf8.encode(`lam/1/reply/${n}`),
  }, key, un64(packet.box)));
  try { return JSON.parse(text.decode(reply)); } finally { reply.fill(0); }
}
