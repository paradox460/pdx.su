import "./custom-elements/md-note";
import "./custom-elements/smart-time";
import { enhanceCodeBlocks } from "./custom-elements/pretty-code";
import SidebarFootnotes from "./enhancements/sidebar-footnotes";
import justifyProse from "./enhancements/justify";
import Toc from "./enhancements/toc";

document.addEventListener("DOMContentLoaded", () => {
  new Toc();
  const footnotes = new SidebarFootnotes();
  enhanceCodeBlocks();
  justifyProse(() => footnotes.reposition());
});
