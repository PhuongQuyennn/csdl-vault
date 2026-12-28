import { PageLayout, SharedLayout } from "./quartz/cfg"
import * as Component from "./quartz/components"

const repoUrl = process.env.SITE_REPO_URL

export const sharedPageComponents: SharedLayout = {
  head: Component.Head(),
  header: [],
  afterBody: [],
  footer: Component.Footer({ links: repoUrl ? { "Mã nguồn trên GitHub": repoUrl } : {} }),
}

const left = [
  Component.PageTitle(),
  Component.MobileOnly(Component.Spacer()),
  Component.Flex({
    components: [
      { Component: Component.Search(), grow: true },
      { Component: Component.Darkmode() },
    ],
  }),
  Component.Explorer({ title: "Mục lục", folderDefaultState: "open" }),
]

const notHome = (page: { fileData: { slug?: string } }) => page.fileData.slug !== "index"

export const defaultContentPageLayout: PageLayout = {
  beforeBody: [
    Component.ConditionalRender({ component: Component.Breadcrumbs({ rootName: "Trang chủ" }), condition: notHome }),
    Component.ArticleTitle(),
    Component.ConditionalRender({ component: Component.ContentMeta(), condition: notHome }),
    Component.ConditionalRender({ component: Component.TagList(), condition: notHome }),
  ],
  left,
  right: [
    Component.DesktopOnly(Component.TableOfContents()),
    Component.Graph(),
    Component.Backlinks(),
  ],
}

export const defaultListPageLayout: PageLayout = {
  beforeBody: [Component.Breadcrumbs({ rootName: "Trang chủ" }), Component.ArticleTitle(), Component.ContentMeta()],
  left,
  right: [],
}
