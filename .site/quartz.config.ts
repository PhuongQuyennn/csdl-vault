import { readFileSync } from "node:fs"
import { QuartzConfig } from "./quartz/cfg"
import * as Plugin from "./quartz/plugins"

// Dùng lại đúng bảng màu SQL kiểu SSMS của vault
const shikiTheme = (name: string) => JSON.parse(readFileSync(`./shiki-themes/${name}.json`, "utf8"))

const baseUrl = process.env.SITE_BASE_URL ?? "localhost:8080"
const siteUrl = `${baseUrl.startsWith("localhost") ? "http" : "https"}://${baseUrl}`

// Mặc định Quartz tải CSS công thức từ cdn.jsdelivr.net, có mạng bị chặn (403) làm hỏng công thức.
// Dùng bản KaTeX đặt ngay trên website (deploy.yml chép vào static/katex).
const latex = {
  ...Plugin.Latex({ renderEngine: "katex" }),
  externalResources: () => ({
    css: [{ content: `${siteUrl}/static/katex/katex.min.css` }],
    js: [
      {
        src: `${siteUrl}/static/katex/copy-tex.min.js`,
        loadTime: "afterDOMReady" as const,
        contentType: "external" as const,
      },
    ],
  }),
}

const config: QuartzConfig = {
  configuration: {
    pageTitle: "IT004 – Cơ sở dữ liệu",
    pageTitleSuffix: " | IT004 – CSDL",
    enableSPA: true,
    enablePopovers: true,
    analytics: null,
    locale: "vi-VN",
    baseUrl,
    ignorePatterns: [".obsidian"],
    defaultDateType: "modified",
    theme: {
      fontOrigin: "googleFonts",
      cdnCaching: true,
      typography: {
        header: "Be Vietnam Pro",
        body: "Be Vietnam Pro",
        code: "JetBrains Mono",
      },
      colors: {
        lightMode: {
          light: "#ffffff",
          lightgray: "#e3e8e6",
          gray: "#87928e",
          darkgray: "#3b4543",
          dark: "#1d2624",
          secondary: "#1c7a63",
          tertiary: "#37ae91",
          highlight: "rgba(55, 174, 145, 0.10)",
          textHighlight: "#fff23688",
        },
        darkMode: {
          light: "#171a1a",
          lightgray: "#323938",
          gray: "#7d8885",
          darkgray: "#d2d8d6",
          dark: "#eef2f1",
          secondary: "#5cc9ae",
          tertiary: "#37ae91",
          highlight: "rgba(55, 174, 145, 0.13)",
          textHighlight: "#b3aa0288",
        },
      },
    },
  },
  plugins: {
    transformers: [
      Plugin.FrontMatter(),
      Plugin.CreatedModifiedDate({ priority: ["frontmatter", "filesystem"] }),
      Plugin.SyntaxHighlighting({
        theme: { light: shikiTheme("ssms-light"), dark: shikiTheme("ssms-dark") },
        keepBackground: false,
      }),
      Plugin.ObsidianFlavoredMarkdown({ enableInHtmlEmbed: false }),
      Plugin.GitHubFlavoredMarkdown(),
      Plugin.TableOfContents(),
      Plugin.CrawlLinks({ markdownLinkResolution: "shortest" }),
      Plugin.Description(),
      latex,
    ],
    filters: [Plugin.RemoveDrafts()],
    emitters: [
      Plugin.AliasRedirects(),
      Plugin.ComponentResources(),
      Plugin.ContentPage(),
      Plugin.FolderPage(),
      Plugin.TagPage(),
      Plugin.ContentIndex({ enableSiteMap: true, enableRSS: false }),
      Plugin.Assets(),
      Plugin.Static(),
      Plugin.Favicon(),
      Plugin.NotFoundPage(),
    ],
  },
}

export default config
