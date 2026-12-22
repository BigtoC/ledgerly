// Converts the OpenWiki tree in ./openwiki into flat GitHub wiki pages.
//
// Usage, from the repository root: node .github/scripts/openwiki_to_github_wiki.mjs <out_dir>
//
// GitHub names a wiki page after its file name alone, so the converter
// flattens the tree, rewrites links between pages to page names and pins
// links into the repository to the commit each page documents. A page whose
// text is unchanged apart from those commits is left as it is, so a run that
// only moves the commit publishes nothing.
//
// A link to a missing page is also repaired in ./openwiki when exactly one page
// has that file name, because OpenWiki itself fixes it only when it next
// rewrites the page. After an unfinished run (.run.json exists) the link is only
// reported, because the missing page may still be written.
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import path from "node:path";

const [outDir] = process.argv.slice(2);
if (!outDir) throw new Error("usage: node .github/scripts/openwiki_to_github_wiki.mjs <out_dir>");
const SRC = "openwiki";
const GH = "https://github.com/BigtoC/ledgerly";
const ACRONYMS = { ui: "UI", ci: "CI", csv: "CSV" };
const SMALL = new Set(["and", "of", "the"]);
const read = (rel) => readFileSync(path.join(SRC, rel), "utf8");
const LAST_SHA = JSON.parse(read(".last-update.json")).gitHead;
const manifest = JSON.parse(read(".page-manifest.json")).pages;
const warn = (msg) => console.log(`::warning title=OpenWiki link::${msg}`);

const gitType = (sha, p) => {
  try {
    return execFileSync("git", ["cat-file", "-t", `${sha}:${p}`], { stdio: ["ignore", "pipe", "ignore"] }).toString().trim();
  } catch {
    return null;
  }
};
const shaOf = (rel) => {
  const sha = manifest[`/${SRC}/${rel}`]?.gitHead ?? LAST_SHA;
  if (gitType(sha, "") !== "tree") throw new Error(`${rel} documents commit ${sha}, which is not on this repository's main branch`);
  return sha;
};

const stemName = (stem) =>
  stem.split("-").map((w, i) => ACRONYMS[w] ?? (i && SMALL.has(w) ? w : w[0].toUpperCase() + w.slice(1))).join("-");

const splitFrontmatter = (text) => {
  const m = text.match(/^---\n([\s\S]*?)\n---\n/);
  return m ? [m[1], text.slice(m[0].length)] : ["", text];
};

// Reading order comes from the quickstart's "Page hierarchy" links.
const hierarchy = splitFrontmatter(read("quickstart.md"))[1].split("## Page hierarchy")[1]?.split("\n## ")[0] ?? "";
const order = [...new Set([...hierarchy.matchAll(/\]\(([a-z0-9-]+\/[a-z0-9-]+\.md)\)/g)].map((m) => m[1]))];
const rank = (rel) => (order.includes(rel) ? order.indexOf(rel) : order.length);
const sections = readdirSync(SRC)
  .filter((d) => !d.startsWith(".") && statSync(path.join(SRC, d)).isDirectory())
  .sort((a, b) => rank(order.find((r) => r.startsWith(`${a}/`))) - rank(order.find((r) => r.startsWith(`${b}/`))) || a.localeCompare(b));

const walk = (dir) =>
  readdirSync(path.join(SRC, dir))
    .filter((f) => !f.startsWith("."))
    .sort()
    .flatMap((f) => (statSync(path.join(SRC, dir, f)).isDirectory() ? walk(path.posix.join(dir, f)) : [path.posix.join(dir, f)]));
const rels = [
  ...readdirSync(SRC).filter((f) => f.endsWith(".md") && f !== "index.md" && f !== "INSTRUCTIONS.md").sort(),
  ...sections.flatMap(walk).filter((rel) => rel.endsWith(".md")),
];
// The quickstart is Home and an index page takes its folder's name. Any other
// page whose name is taken, or is a bare "Overview", gets its folders as a prefix.
const baseName = (rel) =>
  rel === "quickstart.md" ? "Home"
  : rel.endsWith("/index.md") ? stemName(path.posix.basename(path.posix.dirname(rel)))
  : stemName(path.posix.basename(rel, ".md"));
const owns = (rel) => rel === "quickstart.md" || rel.endsWith("/index.md");
const sentence = (s) => s[0].toUpperCase() + s.slice(1).replaceAll("-", " ");
const pages = new Map(); // rel -> {name, title}
for (const rel of rels) {
  const [dir, base] = [path.posix.dirname(rel), baseName(rel)];
  const taken = base === "Overview" || base === "Home" || rels.some((r) => r !== rel && baseName(r) === base);
  const name = !owns(rel) && taken ? [...(dir === "." ? ["Root"] : dir.split("/")), base].map(stemName).join("-") : base;
  if ([...pages.values()].some((p) => p.name === name) || name.startsWith("_")) throw new Error(`two pages map to the wiki page ${name}`);
  const title = splitFrontmatter(read(rel))[0].match(/^title:\s*(["']?)(.*?)\1\s*$/m)?.[2] || sentence(base === "Home" ? "home" : path.posix.basename(owns(rel) ? dir : rel, ".md"));
  pages.set(rel, { name, title });
}

// OpenWiki rejects a page whose hash differs from the one in its manifest and
// claims file, so both follow the repaired page.
const sha256 = (text) => createHash("sha256").update(text).digest("hex");
const repairSource = (rel, from, to) => {
  const old = read(rel);
  const fixed = old
    .split("\n")
    .filter((line) => !line.startsWith(`<!-- openwiki: broken internal link [${from}`))
    .join("\n")
    .replaceAll(`](${from}`, `](${to}`)
    .replaceAll(`]: ${from}`, `]: ${to}`);
  writeFileSync(path.join(SRC, rel), fixed);
  for (const file of [".page-manifest.json", `.claims/${rel.replace(/md$/, "json")}`]) {
    if (existsSync(path.join(SRC, file))) writeFileSync(path.join(SRC, file), read(file).replace(sha256(old), sha256(fixed)));
  }
};

const convertTarget = (target, pageRel, sha) => {
  if (/^[a-z]+:/.test(target) || target.startsWith("#")) return target;
  const [p, ...rest] = target.split("#");
  const anchor = rest.length ? `#${rest.join("#")}` : "";
  const resolved = path.posix.normalize(path.posix.join(path.posix.dirname(pageRel), p)).replace(/\/$/, "");
  if (!resolved.startsWith("..")) {
    let key = resolved.endsWith(".md") ? resolved : path.posix.join(resolved, "index.md");
    if (!pages.has(key)) {
      const same = [...pages.keys()].filter((r) => path.posix.basename(r) === path.posix.basename(key) && !r.endsWith("index.md"));
      if (same.length !== 1) {
        warn(`${pageRel} links to missing page ${target}`);
        return target;
      }
      key = same[0];
      if (existsSync(path.join(SRC, ".run.json"))) {
        warn(`${pageRel} links to missing page ${target}; linked to ${key} instead`);
      } else {
        repairSource(pageRel, p, path.posix.relative(path.posix.dirname(pageRel), key));
        console.log(`::notice title=OpenWiki link::${pageRel} linked to missing page ${target}; repaired to ${key}`);
      }
    }
    return pages.get(key).name + anchor;
  }
  const repoPath = path.posix.normalize(path.posix.join(SRC, path.posix.dirname(pageRel), p)).replace(/\/$/, "");
  const kind = gitType(sha, repoPath);
  if (!kind) warn(`${pageRel} links to ${repoPath}, which is missing at ${sha.slice(0, 7)}`);
  return `${GH}/${kind === "tree" ? "tree" : "blob"}/${sha}/${repoPath}${anchor}`;
};

const convertBody = (body, pageRel, sha) => {
  const out = [];
  let fence = null;
  for (const line of body.split("\n")) {
    const m = line.match(/^\s*(```+|~~~+)/);
    if (m) {
      if (fence === null) fence = m[1];
      else if (m[1].startsWith(fence)) fence = null;
      out.push(line);
    } else if (fence) {
      out.push(line);
    } else if (!/^<!-- openwiki:.*-->$/.test(line)) {
      // Generator notes are hidden on GitHub and split the list around them.
      // Links inside inline code spans stay as written.
      out.push(
        line
          .replace(/^( {0,3}\[[^\]]+\]:\s*)(\S+)/, (_, a, t) => a + convertTarget(t, pageRel, sha))
          .split(/(`+[^`]*`+)/)
          .map((part) =>
            part.startsWith("`")
              ? part
              : part.replace(/(\]\()([^)\s]+)((?:\s+(?:"[^"]*"|'[^']*'))?\))/g, (_, a, t, b) => a + convertTarget(t, pageRel, sha) + b),
          )
          .join(""),
      );
    }
  }
  return out.join("\n");
};

const sourcesBlock = (fm, sha) => {
  const srcs = [...fm.matchAll(/resource:\s*repo:\/\/(\S+)/g)].map((m) => m[1]);
  if (!srcs.length) return "";
  const items = srcs.map((s) => `- [\`${s}\`](${GH}/blob/${sha}/${s})`).join("\n");
  return `\n\n<details>\n<summary>Sources (${srcs.length} files at <code>${sha.slice(0, 7)}</code>)</summary>\n\n${items}\n\n</details>\n`;
};

const written = new Set();
const write = (file, text) => {
  const out = path.join(outDir, file);
  const unpinned = (t) => t.replace(/\b[0-9a-f]{40}\b/g, "").replace(/<code>[0-9a-f]{7}<\/code>/g, "");
  if (!existsSync(out) || unpinned(readFileSync(out, "utf8")) !== unpinned(text)) writeFileSync(out, text);
  written.add(file);
};
mkdirSync(outDir, { recursive: true });
for (const [rel, { name, title }] of pages) {
  const [fm, raw] = splitFrontmatter(read(rel));
  const sha = shaOf(rel);
  let body = raw.replace(/^\n+/, "");
  if (rel.endsWith("index.md")) body = body.replace(/^# Files\n/, `# ${title}\n`);
  write(`${name}.md`, `${convertBody(body, rel, sha).replace(/\n+$/, "")}\n${sourcesBlock(fm, sha)}`);
}

const side = ["**[Home](Home)**", ...rels.filter((r) => !r.includes("/") && r !== "quickstart.md").map((r) => `- [${pages.get(r).title}](${pages.get(r).name})`), ""];
for (const s of sections) {
  const index = pages.get(`${s}/index.md`);
  side.push(index ? `**[${index.title}](${index.name})**` : `**${stemName(s).replaceAll("-", " ")}**`);
  const members = rels.filter((r) => r.startsWith(`${s}/`) && r !== `${s}/index.md`);
  for (const r of members.sort((a, b) => rank(a) - rank(b) || a.localeCompare(b))) side.push(`- [${pages.get(r).title}](${pages.get(r).name})`);
  side.push("");
}
write("_Sidebar.md", side.join("\n"));
write(
  "_Footer.md",
  "Generated by OpenWiki. Don't edit these pages here: CI regenerates them from the `openwiki-source` branch of this wiki's Git repository.\n",
);
for (const f of readdirSync(outDir)) if (f.endsWith(".md") && !written.has(f)) rmSync(path.join(outDir, f));
console.log(`${pages.size} pages converted into ${outDir}`);
