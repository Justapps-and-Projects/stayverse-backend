#!/usr/bin/env node
// Read-only checks: never print environment contents or signing credentials.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..', 'stayverse-expo');
process.env.APP_ENV = 'production';
const results = [];
for (const [target, packageName] of [['agent', 'com.stayverse.agent.app'], ['user', 'com.stayversepro.app']]) {
  const dir = path.join(root, 'apps', `${target}-app`);
  const profile = require(path.join(dir, 'eas.json')).build.production;
  // Apply exactly the profile used by EAS, so shell development variables cannot hide drift.
  Object.assign(process.env, profile.env);
  const config = require(path.join(dir, 'app.config.js'))({ config: {} });
  const gradlePath = path.join(dir, 'android/app/build.gradle');
  const hasNative = fs.existsSync(gradlePath);
  const gradle = hasNative ? fs.readFileSync(gradlePath, 'utf8') : '';
  const nativeVersion = hasNative ? Number(gradle.match(/versionCode\s+(\d+)/)?.[1]) : config.android.versionCode;
  const nativePackage = hasNative ? gradle.match(/applicationId\s+['"]([^'"]+)/)?.[1] : config.android.package;
  assert.equal(nativePackage, packageName, `${target}: native Android package mismatch`);
  assert.equal(config.android.package, packageName, `${target}: Expo Android package mismatch`);
  assert.equal(nativeVersion, config.android.versionCode, `${target}: native Android version drift`);
  assert.ok(nativeVersion > 50, `${target}: must exceed known historical APK version codes`);
  if (hasNative) assert.ok(gradle.includes(`versionName "${config.version}"`), `${target}: Android version name drift`);
  assert.ok(config.plugins.includes('expo-apple-authentication'), `${target}: Apple sign-in missing`);
  assert.equal(config.ios.entitlements?.['aps-environment'], 'production', `${target}: push entitlement missing`);
  const name = target === 'agent' ? 'StayverseAgent' : 'Stayverse';
  const plistPath = path.join(dir, `ios/${name}/Info.plist`);
  if (fs.existsSync(plistPath)) {
  const plist = fs.readFileSync(plistPath, 'utf8');
  const pbx = fs.readFileSync(path.join(dir, `ios/${name}.xcodeproj/project.pbxproj`), 'utf8');
  assert.ok(plist.includes(`<string>${config.ios.buildNumber}</string>`), `${target}: iOS build drift`);
  assert.ok(plist.includes(`<string>${config.version}</string>`), `${target}: iOS version drift`);
  assert.ok(pbx.includes(`CURRENT_PROJECT_VERSION = ${config.ios.buildNumber};`), `${target}: Xcode build drift`);
  }
  const env = config.extra.stayverse;
  for (const key of ['API_BASE_URL', 'SOCKET_URL']) {
    assert.equal(env[key], 'https://stayverse-backend-v2.onrender.com', `${target}: unexpected ${key}`);
  }
  results.push({ app: target, version: config.version, androidBuild: nativeVersion, iosBuild: config.ios.buildNumber, package: nativePackage, nativeAndroidCheck: hasNative ? 'compared' : 'absent; EAS prebuild required' });
}
assert.notEqual(results[0].package, results[1].package);
console.log(JSON.stringify({ status: 'PASS', checks: 'configuration only; signing/device/API validation required separately', apps: results }, null, 2));
