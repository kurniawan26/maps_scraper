import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isBlockedAddress } from '../src/util.js';
import { hostAllowed } from '../src/guard.js';

const BLOCKED = [
  '127.0.0.1', '10.1.2.3', '172.17.0.2', '192.168.1.1', '169.254.169.254', '100.64.0.1',
  '0.0.0.0', '255.255.255.255', '::', '::1', '[::1]', '[::]', '::ffff:127.0.0.1',
  '[::ffff:7f00:1]', '[::ffff:a9fe:a9fe]', '[::ffff:ac11:2]', '[::7f00:1]', '[64:ff9b::7f00:1]',
  '[2002:7f00:1::]', '[2001:0:4136:e378:8000:63bf:3fff:fdd2]', 'fd00::1', '[fe80::1%25eth0]',
  'ff02::1', 'garbage', '', '[]'
];

const ALLOWED = ['8.8.8.8', '142.250.4.100', '2606:4700::6810:84e5', '[2404:6800:4003:c00::64]'];

test('alamat internal dan bentuk penyamarannya diblokir', () => {
  for (const address of BLOCKED) assert.equal(isBlockedAddress(address), true, address);
});

test('alamat publik tidak diblokir', () => {
  for (const address of ALLOWED) assert.equal(isBlockedAddress(address), false, address);
});

test('hostAllowed menolak literal IPv6 berkurung dari URL', async () => {
  for (const url of ['http://[::1]/', 'http://[::ffff:127.0.0.1]/', 'http://[::ffff:169.254.169.254]/']) {
    assert.equal(await hostAllowed(new URL(url).hostname), false, url);
  }
});
