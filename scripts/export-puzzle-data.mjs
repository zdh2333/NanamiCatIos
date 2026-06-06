import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const source = readFileSync(join(root, "src/main.jsx"), "utf8");

function extractConst(name) {
  const re = new RegExp(`const ${name} = ([\\s\\S]*?);\\n\\n`, "m");
  const match = source.match(re);
  if (!match) throw new Error(`Missing ${name}`);
  return eval(`(${match[1]})`);
}

const payload = {
  textGroupBank: extractConst("textGroupBank"),
  puzzleThemes: extractConst("puzzleThemes"),
  redHerringNotes: extractConst("redHerringNotes"),
  visualConceptSets: extractConst("visualConceptSets"),
  englishPuzzleTerms: extractConst("englishPuzzleTerms"),
  englishImageHints: extractConst("englishImageHints"),
  maxMistakes: 4,
  textPuzzleCount: 100,
  imagePuzzleCount: 20
};

const out = join(root, "NanamiCat-iOS/NanamiCat/Resources/puzzle-data.json");
writeFileSync(out, JSON.stringify(payload, null, 2));
console.log("Wrote", out);
