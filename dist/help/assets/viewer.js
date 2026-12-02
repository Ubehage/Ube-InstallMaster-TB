"use strict";
// The viewer: index.html holds the topic tree and the article in two frames.
// The address after # names the article shown (index.html#learn/variables.html),
// so a page of the manual can be bookmarked, and Studio can open one.
// Without scripts the two frames still work: the tree's links open in the
// article frame by its name.
(() => {
  const article = document.querySelector('iframe[name="article"]');
  const tree = document.querySelector('iframe[name="navigation"]');
  const pages = new Set(window.HELP_PAGES || []);
  const home = "about/contents.html";
  const baseTitle = document.title;

  // Only pages of this manual are ever loaded into the frame.
  function wanted() {
    let route;
    try { route = decodeURIComponent(window.location.hash.slice(1)); } catch { return home; }
    if (!route) return home;
    const parts = route.split("#");
    if (parts.length > 2 || !pages.has(parts[0])) return home;
    if (parts[1] && !/^[A-Za-z][\w-]*$/.test(parts[1])) return parts[0];
    return route;
  }

  let current = home;       // what the article frame shows, as it last reported
  let awaited = "";         // a page asked for and not yet reported

  function select() {
    tree.contentWindow.postMessage({ type: "uim-help:selection", path: current.split("#")[0] }, "*");
  }
  function show() {
    const route = wanted();
    if (route !== current) {
      awaited = route.split("#")[0];
      current = route;
      article.src = route;
    }
    select();
  }

  window.addEventListener("hashchange", show);
  tree.addEventListener("load", select);
  window.addEventListener("message", event => {
    const data = event.data;
    if (!data || event.source !== article.contentWindow || data.type !== "uim-help:page" || typeof data.path !== "string") return;
    const path = data.path.split("#")[0];
    if (!pages.has(path)) return;
    // The page the frame started with may report after another was asked for.
    if (awaited && path !== awaited) return;
    awaited = "";
    current = data.path;
    if (wanted() !== current) window.history.replaceState(null, "", "#" + current);
    document.title = typeof data.title === "string" && data.title ? data.title : baseTitle;
    select();
  });
  show();
})();
