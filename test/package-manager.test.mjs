import assert from 'node:assert/strict';
import {readFile, readdir} from 'node:fs/promises';
import {test} from 'node:test';

const root=new URL('../',import.meta.url);
const file=name=>readFile(new URL(name,root),'utf8');

test('dependency tooling has one Bun lockfile and no npm command in CI or Docker',async()=>{
 const names=await readdir(root);
 assert.ok(names.includes('bun.lock'),'bun.lock must be tracked as the dependency lockfile');
 assert.ok(!names.includes('package-lock.json'),'legacy npm lockfile must not be present');
 const ci=await file('.github/workflows/test.yaml');
 const docker=await file('Dockerfile');
 assert.doesNotMatch(ci+'\n'+docker,/(?:^|[\s"'\/])(?:npm|npx)\s+(?:ci|install|test|audit|exec)\b/m);
 assert.match(ci,/bun audit --prod/);
 assert.match(docker,/bun install --frozen-lockfile --production/);
});
