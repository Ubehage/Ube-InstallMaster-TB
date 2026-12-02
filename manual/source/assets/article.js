"use strict";
// An article: tells the viewer which page it is, and marks the section being
// read in the bar at the top. Without scripts the page reads the same.
(() => {
  const root = document.documentElement;
  const path = root.dataset.docPath;
  const framed = window.parent !== window;
  const nav = document.querySelector(".page-nav");
  const sectionLinks = [...document.querySelectorAll('.page-nav a[href^="#"]')];

  // Inside the viewer the tree is already beside the page.
  if (framed) for (const link of document.querySelectorAll(".viewer-link")) link.hidden = true;

  function measure() {
    if (nav) root.style.setProperty("--page-nav-height", (nav.getBoundingClientRect().height + 12) + "px");
  }
  measure();
  if (nav && typeof ResizeObserver !== "undefined") new ResizeObserver(measure).observe(nav);
  else window.addEventListener("resize", measure);

  function announce() {
    if (framed && path) window.parent.postMessage({ type: "uim-help:page", path: path + window.location.hash, title: document.title }, "*");
  }

  function markSection() {
    if (!sectionLinks.length) return;
    let selected = sectionLinks[0].hash;
    const top = (nav ? nav.getBoundingClientRect().height : 0) + 40;
    for (const link of sectionLinks) {
      const target = document.getElementById(link.hash.slice(1));
      if (target && target.getBoundingClientRect().top <= top) selected = link.hash;
    }
    // The last section may be too short to reach the top of the window.
    if (window.scrollY > 0 && Math.ceil(window.scrollY + window.innerHeight) >= root.scrollHeight - 2) {
      selected = sectionLinks[sectionLinks.length - 1].hash;
    }
    for (const link of sectionLinks) {
      if (link.hash === selected) link.setAttribute("aria-current", "location");
      else link.removeAttribute("aria-current");
    }
  }
  let waiting = false;
  window.addEventListener("scroll", () => {
    if (waiting) return;
    waiting = true;
    window.requestAnimationFrame(() => { waiting = false; markSection(); });
  }, { passive: true });
  window.addEventListener("hashchange", () => { announce(); markSection(); });
  markSection();
  announce();
  window.addEventListener("pageshow", announce);
})();
