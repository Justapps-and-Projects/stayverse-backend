const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const plist = require('@expo/plist').default;
const { readAgentFirebaseConfig } = require('./firebase-config');
const root = path.resolve(__dirname, '..');
const expected = '576811326554-msfgvqpar85mk5mit7u38e6iuhq96a5c.apps.googleusercontent.com';

test('build and native Firebase configurations use the verified Agent client', () => {
  const config = readAgentFirebaseConfig(root, {});
  assert.equal(config.iosClientId, expected);
  assert.equal(config.projectId, 'stayverse-82fdd');
  for (const relative of ['GoogleService-Info.plist', 'config/firebase/GoogleService-Info.plist', 'ios/StayverseAgent/GoogleService-Info.plist']) {
    const file = path.join(root, relative);
    if (!fs.existsSync(file) && relative.startsWith('ios/')) continue;
    const data = plist.parse(fs.readFileSync(file, 'utf8'));
    assert.equal(data.CLIENT_ID, expected);
    assert.equal(data.BUNDLE_ID, 'com.stayverse.agent.app');
    assert.equal(data.REVERSED_CLIENT_ID, config.reversedClientId);
  }
  const infoPath = path.join(root, 'ios/StayverseAgent/Info.plist');
  if (fs.existsSync(infoPath)) {
    const info = plist.parse(fs.readFileSync(infoPath, 'utf8'));
    assert.ok(info.CFBundleURLTypes.some(row => row.CFBundleURLSchemes.includes(config.reversedClientId)));
  }
});
test('rejects stale environment overrides', () => {
  assert.throws(() => readAgentFirebaseConfig(root, { EXPO_PUBLIC_GOOGLE_AGENT_IOS_CLIENT_ID: 'old.apps.googleusercontent.com' }), /conflicts/);
  assert.equal(readAgentFirebaseConfig(root, { EXPO_PUBLIC_GOOGLE_AGENT_IOS_CLIENT_ID: expected }).iosClientId, expected);
});
test('rejects wrong projects and incomplete downloaded plists', () => {
  const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'agent-firebase-test-'));
  const data = plist.parse(fs.readFileSync(path.join(root, 'GoogleService-Info.plist'), 'utf8'));
  try {
    fs.writeFileSync(path.join(temp, 'GoogleService-Info.plist'), plist.build({ ...data, PROJECT_ID: 'wrong-project' }));
    assert.throws(() => readAgentFirebaseConfig(temp, {}), /must target/);
    fs.writeFileSync(path.join(temp, 'GoogleService-Info.plist'), plist.build({ ...data, CLIENT_ID: '' }));
    assert.throws(() => readAgentFirebaseConfig(temp, {}), /missing/);
    fs.writeFileSync(path.join(temp, 'GoogleService-Info.plist'), plist.build({ ...data, REVERSED_CLIENT_ID: 'old' }));
    assert.throws(() => readAgentFirebaseConfig(temp, {}), /inconsistent/);
  } finally { fs.rmSync(temp, { recursive: true, force: true }); }
});
