import {readFileSync,writeFileSync,readdirSync} from 'node:fs';
import {join} from 'node:path';
import {patchHTML} from './patch.mjs';
const root=process.argv[2]||'/app';
const pages=[join(root,'index.html')];
(function walk(dir){for(const e of readdirSync(dir,{withFileTypes:true})){const p=join(dir,e.name);if(e.isDirectory())walk(p);else if(e.name.endsWith('.html'))pages.push(p);}})(join(root,'site'));
for(const path of pages){
 const html=patchHTML(readFileSync(path,'utf8'));
 const policy=(html.match(/connect-src[^;"]*/)||[''])[0];
 if(!policy.includes("'self'"))throw Error(`connect-src still lacks 'self' in ${path}: ${policy}`);
 writeFileSync(path,html);
}
console.log(`connect-src 'self' restored on ${pages.length} public pages.`);
