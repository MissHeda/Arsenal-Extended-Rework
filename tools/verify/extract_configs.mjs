// Extract only the config files (config.bin -> config.cpp, or config.cpp as-is) from PBOs.
// usage: node extract_configs.mjs <debin dir> <out dir> <file.pbo | dir with pbos> [...]  [--list] [--text]
//   --text  also write every other text source a config.cpp may #include (.hpp .h .inc .cpp)
// Uses pbo.mjs / rap.mjs of the "debin" tool folder (same author); nothing but configs is written.
import fs from "fs"; import path from "path"; import { pathToFileURL } from "url";
const args = process.argv.slice(2), list = args.includes("--list"), allText = args.includes("--text");
const [debinDir, outDir, ...inputs] = args.filter(a => !a.startsWith("--"));
if (!debinDir || !outDir || !inputs.length) { console.error("usage: node extract_configs.mjs <debin dir> <out dir> <pbo|dir>... [--list]"); process.exit(2); }
const { readPbo } = await import(pathToFileURL(path.join(debinDir, "pbo.mjs")).href);
const { isRap, derapify } = await import(pathToFileURL(path.join(debinDir, "rap.mjs")).href);
const pbos = [];
for (const inp of inputs) {
  const st = fs.statSync(inp);
  if (st.isFile()) pbos.push(inp);
  else for (const f of fs.readdirSync(inp).sort()) if (/\.pbo$/i.test(f)) pbos.push(path.join(inp, f));
}
let nCfg = 0, nFail = 0;
for (const file of pbos) {
  let pbo;
  try { pbo = readPbo(file); } catch (e) { console.log(`FAILED ${file}: ${e.message}`); nFail++; continue; }
  const base = path.basename(file).replace(/\.pbo$/i, "");
  if (list) console.log(`${file}: ${pbo.entries.length} entries, prefix=${pbo.props.prefix || ""}`);
  for (const e of pbo.entries) {
    if (!/(^|\\)config\.(bin|cpp)$/i.test(e.name) && !(allText && /\.(hpp|h|inc|cpp)$/i.test(e.name))) continue;
    if (list) { console.log(`  ${e.name} ${e.size}`); continue; }
    try {
      const data = pbo.read(e);
      const text = isRap(data) ? derapify(data) : data.toString("utf8");
      const dst = path.join(outDir, base, e.name.replace(/\\/g, path.sep).replace(/config\.bin$/i, "config.cpp"));
      fs.mkdirSync(path.dirname(dst), { recursive: true });
      fs.writeFileSync(dst, typeof text === "string" ? text : String(text));
      fs.writeFileSync(path.join(outDir, base, "$PBOPREFIX$"), pbo.props.prefix || "");
      nCfg++;
    } catch (err) { console.log(`FAILED ${file} :: ${e.name}: ${err.message}`); nFail++; }
  }
  pbo.close();
}
console.log(`done: ${pbos.length} pbos, ${nCfg} configs written, ${nFail} failed`);
process.exit(nFail ? 1 : 0);
