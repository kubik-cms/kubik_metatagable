// Sync <link rel="canonical"> from optional body meta after Turbo visits.
// Host layout should render: <meta id="page-canonical-href" content="…" hidden>
function kubikSyncCanonicalLink() {
  const meta = document.getElementById("page-canonical-href")
  const href = meta?.getAttribute("content")?.trim()
  const link = document.getElementById("page-canonical-link")

  if (!href) {
    link?.remove()
    return
  }

  if (link) {
    link.href = href
    return
  }

  const created = document.createElement("link")
  created.rel = "canonical"
  created.id = "page-canonical-link"
  created.href = href
  document.head.appendChild(created)
}

document.addEventListener("turbo:load", kubikSyncCanonicalLink)