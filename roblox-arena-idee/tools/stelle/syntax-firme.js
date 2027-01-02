// Controllo sintassi Luau delle firme con il parser del simulatore.
// Uso: node tools/stelle/syntax-firme.js [id ...]   (senza id: tutti i file di Server/Firme)
const fs = require("fs");
const path = require("path");
const { VM } = require("../sim/luavm.js");
const dir = path.join(__dirname, "../../src/ArenaIdee/Server/Firme");
let ids = process.argv.slice(2);
if (!ids.length) ids = fs.readdirSync(dir).filter((f) => f.endsWith(".luau")).map((f) => f.slice(0, -5));
const vm = new VM();
let bad = 0;
for (const id of ids) {
  const f = path.join(dir, id + ".luau");
  if (!fs.existsSync(f)) { console.log("manca: " + id); bad++; continue; }
  try { vm.load(fs.readFileSync(f, "utf8"), "Firme/" + id + ".luau"); }
  catch (e) { bad++; console.log("SINTASSI " + id + ": " + (e && e.message ? e.message : e)); }
}
console.log("sintassi controllata: " + ids.length + " file, errori: " + bad);
process.exitCode = bad ? 1 : 0;
