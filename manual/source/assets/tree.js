"use strict";
// The topic tree: filtering by what is typed, and marking the page the
// article frame shows. Without scripts the tree is still a list of links.
(() => {
  const filter = document.querySelector("#topic-filter");
  const clear = document.querySelector("#clear-filter");
  const status = document.querySelector("#filter-status");
  const tree = document.querySelector("#topic-tree");
  const entries = [...tree.querySelectorAll("li[data-search]")];
  const branches = [...tree.querySelectorAll("details")];
  const framed = window.parent !== window;
  let before = null;        // which branches were open before filtering began

  // Opened on its own, the tree has no article frame beside it.
  if (!framed) for (const link of document.querySelectorAll('a[target="article"]')) link.removeAttribute("target");
  document.querySelector(".filter-row").hidden = false;

  function applyFilter() {
    const words = filter.value.trim().toLowerCase().split(/\s+/).filter(Boolean);
    const filtering = words.length > 0;
    if (filtering && !before) before = { open: branches.map(branch => branch.open), scroll: window.scrollY };
    let count = 0;
    for (const entry of entries) {
      const text = entry.dataset.search.toLowerCase();
      entry.hidden = !words.every(word => text.includes(word));
      if (!entry.hidden) count++;
    }
    for (const branch of [...branches].reverse()) {
      const matches = [...branch.querySelectorAll("li[data-search]")].some(entry => !entry.hidden);
      branch.parentElement.hidden = !matches;
      if (filtering && matches) branch.open = true;
    }
    if (!filtering && before) {
      branches.forEach((branch, index) => { branch.open = before.open[index]; });
      window.scrollTo(0, before.scroll);
      before = null;
    }
    clear.hidden = !filtering;
    status.textContent = !filtering ? "" : count ? `${count} ${count === 1 ? "topic" : "topics"}` : "Nothing matches. Try another word.";
  }
  filter.addEventListener("input", applyFilter);
  filter.addEventListener("keydown", event => {
    if (event.key === "Escape") { filter.value = ""; applyFilter(); }
    if (event.key === "Enter") {
      const first = entries.find(entry => !entry.hidden);
      if (first && filter.value.trim()) first.querySelector("a").click();
    }
  });
  clear.addEventListener("click", () => { filter.value = ""; applyFilter(); filter.focus(); });

  function select(path) {
    let chosen = null;
    for (const link of document.querySelectorAll("a[data-path]")) {
      if (link.dataset.path === path) {
        link.setAttribute("aria-current", "page");
        if (!chosen && tree.contains(link)) chosen = link;
      } else link.removeAttribute("aria-current");
    }
    if (!chosen) return;
    let ancestor = chosen.parentElement;
    while (ancestor && ancestor !== tree) {
      if (ancestor.tagName === "DETAILS") ancestor.open = true;
      ancestor = ancestor.parentElement;
    }
    chosen.scrollIntoView({ block: "nearest" });
  }
  window.addEventListener("message", event => {
    if (event.source === window.parent && event.data && event.data.type === "uim-help:selection" && typeof event.data.path === "string") select(event.data.path);
  });
  applyFilter();
})();
