import {exchange, siteOrigin} from './protocol.mjs';
import {onPage} from './page.mjs';

const en = {
  title: 'Site logins', pairHint: 'Paste the session code from Security & backup → Browser connection.',
  connect: 'Connect', choose: 'Account on this site', pick: 'Choose an account', empty: 'No matching accounts',
  fill: 'Fill selected login', new: 'New login', edit: 'Update password', user: 'Username', pass: 'Password',
  forget: 'Forget pairing in this browser', cancel: 'Cancel', create: 'Confirm new login', update: 'Replace local password',
  review: 'Enter the credentials here. Saving changes the local vault, not the website.',
  verify: 'Change the password on the website first and check that the new one works. Saving here replaces the password for the selected local login. The old password is not kept.',
  site: 'Open a supported HTTPS site and click the extension again.', page: 'The tab or page changed. Reopen the extension.',
  form: 'No unambiguous visible login form with a same-site HTTPS POST. Nothing was filled.',
  pair: 'Connection unavailable. Unlock the app, enable the connection and paste its current code.',
  busy: 'Another request is in progress. Try again.', changed: 'Account changed or already exists. Reopen and select it again.',
  missing: 'Enter a username and password.', done: 'Filled. Review the page and sign in yourself.', saved: 'Saved in the local vault.',
};
const zh = {
  title: '本站账号', pairHint: '粘贴「安全与备份 → 浏览器连接」中的本次配对码。',
  connect: '连接保险库', choose: '此网站的账号', pick: '请选择账号', empty: '此站暂无匹配账号',
  fill: '填入所选账号', new: '新建账号', edit: '更新密码', user: '用户名', pass: '密码',
  forget: '在此浏览器忘记配对', cancel: '取消', create: '确认新建账号', update: '确认覆盖本地密码',
  review: '请在这里输入凭据。保存只修改本地保险库，不会修改网站账号。',
  verify: '请先在网站完成改密，确认新密码可以登录。这里仅覆盖所选账号的本地密码，旧密码不会保留。',
  site: '请在支持的 HTTPS 页面重新点击扩展。', page: '标签页或页面已改变，请重新打开扩展。',
  form: '没有找到唯一、可见且向同站 HTTPS 提交的登录表单，未填入。',
  pair: '未能连接。请解锁应用、开启连接并粘贴当前配对码。', busy: '另一请求正在处理，请稍后再试。',
  changed: '账号已改变或已存在，请重新打开扩展并选择账号。', missing: '请填写用户名和密码。',
  done: '已填入。请核对页面后自行登录。', saved: '已保存到本地保险库。',
};
const isZh = chrome.i18n.getUILanguage().toLowerCase().startsWith('zh');
const msg = isZh ? zh : en;
document.documentElement.lang = isZh ? 'zh' : 'en';
const el = id => document.getElementById(id);
for (const node of document.querySelectorAll('[data-msg]')) node.textContent = msg[node.dataset.msg];
const status = key => { el('status').textContent = msg[key] || ''; };
let target, code = '', rows = [], editing = null;
function section(id) { for (const name of ['pair', 'accounts', 'editor']) el(name).hidden = name !== id; }
async function tabNow() {
  const [tab] = await chrome.tabs.query({active: true, currentWindow: true});
  if (!tab?.id || !tab.url) throw Error('site');
  return {tabId: tab.id, origin: siteOrigin(tab.url)};
}
async function inspect(op = 'probe', login = null) {
  const tab = await tabNow();
  if (tab.tabId !== target.tabId || tab.origin !== target.origin) throw Error('page');
  const injection = target.doc ? {tabId: tab.tabId, documentIds: [target.doc]} : {tabId: tab.tabId, frameIds: [0]};
  let result;
  try {
    [result] = await chrome.scripting.executeScript({
      target: injection, world: 'ISOLATED', func: onPage, args: [op, tab.origin, login],
    });
  } catch { throw Error('page'); }
  if (result?.frameId !== 0 || !result.documentId || (target.doc && target.doc !== result.documentId)) throw Error('page');
  if (!result.result) throw Error(op === 'probe' ? 'page' : 'form');
  target.doc = result.documentId;
}
async function send(command) {
  await inspect(command.op === 'fill' ? 'canFill' : 'probe');
  let reply;
  try { reply = await exchange(code, {...command, origin: target.origin}); }
  catch (err) { throw Error(err.message === 'busy' ? 'busy' : 'pair'); }
  if (reply.error) throw Error('changed');
  return reply;
}
function selected() { return rows.find(row => row.id === el('items').value); }
function selection() { el('edit').disabled = el('fill').disabled = !selected(); }
async function reload() {
  const reply = await send({op: 'list'});
  rows = reply.rows;
  el('items').replaceChildren(new Option(rows.length ? msg.pick : msg.empty, ''));
  for (const row of rows) el('items').add(new Option(`${row.title} — ${row.user}`, row.id));
  selection();
  section('accounts');
}
async function forget() {
  code = ''; rows = []; editing = null;
  el('items').replaceChildren(); el('pass').value = el('user').value = el('code').value = '';
  await chrome.storage.session.remove('pair');
  section('pair');
}
async function run(task) {
  el('panel').disabled = true;
  status('');
  try { await task(); }
  catch (err) {
    if (err.message === 'pair') await forget();
    if (err.message === 'site' || err.message === 'page') section('');
    status(Object.hasOwn(msg, err.message) ? err.message : 'page');
  } finally { el('panel').disabled = false; }
}
el('items').addEventListener('change', selection);
el('connect').onclick = () => run(async () => {
  code = el('code').value.trim(); el('code').value = '';
  await reload();
  await chrome.storage.session.set({pair: {code, expires: Date.now() + 15 * 60_000}});
});
el('forget').onclick = () => run(forget);
el('fill').onclick = () => run(async () => {
  const row = selected();
  if (!row) throw Error('changed');
  const login = await send({op: 'fill', id: row.id, rev: row.rev});
  try { await inspect('fill', {user: login.user, pass: login.pass}); } finally { login.pass = ''; }
  status('done');
});
function edit(row) {
  editing = row;
  el('user').value = row?.user || ''; el('user').readOnly = !!row; el('pass').value = '';
  el('save').textContent = row ? msg.update : msg.create;
  el('editorHint').textContent = row ? msg.verify : msg.review;
  status(''); section('editor'); el(row ? 'pass' : 'user').focus();
}
el('new').onclick = () => edit(null);
el('edit').onclick = () => { if (selected()) edit(selected()); };
el('cancel').onclick = () => { el('pass').value = el('user').value = ''; editing = null; status(''); section('accounts'); };
el('save').onclick = () => run(async () => {
  const user = el('user').value, pass = el('pass').value;
  if (!user.trim() || !pass) throw Error('missing');
  el('pass').value = '';
  const command = editing ? {op: 'update', id: editing.id, rev: editing.rev} : {op: 'create'};
  await send({...command, user, pass});
  editing = null; el('user').value = '';
  await reload(); status('saved');
});
window.addEventListener('pagehide', () => { code = ''; rows = []; editing = null; el('pass').value = el('code').value = ''; });
await run(async () => {
  target = await tabNow();
  el('site').textContent = target.origin;
  await inspect();
  const {pair} = await chrome.storage.session.get('pair');
  if (!pair || Date.now() >= pair.expires) { await forget(); return; }
  code = pair.code;
  await reload();
});
