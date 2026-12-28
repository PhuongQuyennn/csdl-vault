// Chuẩn bị nội dung cho Quartz: chép ghi chú trong vault sang thư mục tạm rồi chỉnh trên BẢN SAO.
// Ghi chú gốc trong vault không bị thay đổi.
// Dùng: node .site/prepare.mjs <vault> <thư mục content đầu ra>
import { execFileSync } from "node:child_process"
import fs from "node:fs"
import path from "node:path"

const [vault, out] = process.argv.slice(2).map((p) => path.resolve(p))
if (!vault || !out) throw new Error("Thiếu tham số: prepare.mjs <vault> <out>")

// Chỉ những thư mục này được đưa lên web. Thêm thư mục mới thì thêm vào đây.
const PUBLISH = [
  "00 Trang chủ",
  "01 Bài giảng",
  "02 Thực hành",
  "03 CSDL mẫu",
  "04 Bài tập & Đề thi",
  "05 Cheatsheet",
]
const HOME = "00 Trang chủ/Trang chủ.md"

const lastCommitDate = (rel) => {
  try {
    return execFileSync("git", ["-C", vault, "log", "-1", "--format=%cI", "--", rel], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
    }).trim()
  } catch {
    return ""
  }
}

function convert(rel, text) {
  text = text.replace(/^\uFEFF/, "").replace(/\r\n/g, "\n")
  let front = ""
  const fm = text.match(/^---\n([\s\S]*?)\n---\n/)
  if (fm) {
    front = fm[1]
    text = text.slice(fm[0].length)
  }
  // Dùng tiêu đề H1 đầu ghi chú làm tiêu đề trang (tránh hiện hai tiêu đề)
  const h1 = text.match(/^\s*# (.+)\n/)
  if (h1 && !/^title:/m.test(front)) {
    front += `\ntitle: ${JSON.stringify(h1[1].replace(/[`*]/g, "").trim())}`
    text = text.slice(h1[0].length)
  }
  const date = lastCommitDate(rel)
  if (date && !/^modified:/m.test(front)) front += `\nmodified: ${date}`
  // Trang chủ trở thành index của website
  text = text.replace(/\[\[Trang chủ(\\?\|[^\]]*)?\]\]/g, (_, a) => `[[index${a ?? "|Trang chủ"}]]`)
  return `---\n${front.trim()}\n---\n${text}`
}

fs.rmSync(out, { recursive: true, force: true })
let count = 0
for (const dir of PUBLISH) {
  const root = path.join(vault, dir)
  if (!fs.existsSync(root)) {
    console.warn(`Bỏ qua thư mục không tồn tại: ${dir}`)
    continue
  }
  for (const entry of fs.readdirSync(root, { recursive: true, withFileTypes: true })) {
    if (!entry.isFile()) continue
    const src = path.join(entry.parentPath ?? entry.path, entry.name)
    const rel = path.relative(vault, src).split(path.sep).join("/")
    const dest = path.join(out, rel === HOME ? "index.md" : rel)
    fs.mkdirSync(path.dirname(dest), { recursive: true })
    if (rel.endsWith(".md")) fs.writeFileSync(dest, convert(rel, fs.readFileSync(src, "utf8")))
    else fs.copyFileSync(src, dest)
    count++
  }
}
if (!fs.existsSync(path.join(out, "index.md"))) throw new Error(`Không tìm thấy trang chủ: ${HOME}`)
console.log(`Đã chuẩn bị ${count} file`)
