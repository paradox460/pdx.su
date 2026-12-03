import debounce from "lodash/debounce";
import type { DebouncedFunc } from "lodash";

const refSelector = ".footnote-ref a, a[id^='fnref']";

export default class SidebarFootnotes {
  private footnotesElem: HTMLElement = document.querySelector(
    '.footnotes, section[role="doc-endnotes"]',
  );

  private matcher: MediaQueryList;

  constructor() {
    if (this.footnotesElem) {
      this.footnotesElem.dataset.sidebar = "";
      this.matcher = window.matchMedia("screen and (min-width: 86rem)");
      this.matcher.addEventListener("change", (e) => this.handleResize(e));
      this.handleResize(this.matcher);

      this.hoverHighlight();
    }
  }

  reposition() {
    if (this.footnotesElem) this.handleResize(this.matcher);
  }

  private handleResize({ matches: enabled }) {
    if (enabled) {
      this.footnotesElem.dataset.sidebar = "";
      let previousBottom = 0;
      for (let fn of this.footnotesElem.querySelectorAll(
        "li",
      ) as NodeListOf<HTMLElement>) {
        const inlineNote = document.querySelector(`a[href='#${fn.id}']`);
        if (!inlineNote) continue;

        let top = window.scrollY + inlineNote.getBoundingClientRect().top;

        let { height } = fn.getBoundingClientRect();
        if (previousBottom > top) {
          top = previousBottom + 10;
        }

        fn.style.setProperty("--top", `${top}px`);

        previousBottom = top + height;
      }

      return;
    }
    delete this.footnotesElem.dataset.sidebar;
  }

  private hoverHighlight() {
    const handlers = new Map<
      string,
      { enter: DebouncedFunc<() => void>; leave: DebouncedFunc<() => void> }
    >();
    for (let el of document.querySelectorAll(refSelector)) {
      const footnoteId = el.getAttribute("href");
      const footnote: HTMLElement = footnoteId && document.querySelector(footnoteId);
      if (!footnote || handlers.has(footnoteId)) continue;
      handlers.set(footnoteId, {
        enter: debounce(
          () => {
            footnote.dataset.hover = "";
          },
          100,
          { leading: true },
        ),
        leave: debounce(() => {
          delete footnote.dataset.hover;
        }, 100),
      });
    }

    // Delegated: Justif re-renders paragraphs as clones, dropping listeners
    // attached to the refs themselves.
    const handlersFor = (e: MouseEvent) => {
      const ref = (e.target as Element).closest?.(refSelector);
      if (!ref || ref.contains(e.relatedTarget as Node | null)) return;
      return handlers.get(ref.getAttribute("href"));
    };
    document.addEventListener("mouseover", (e) => {
      const h = handlersFor(e);
      if (!h) return;
      h.leave.cancel();
      h.enter();
    });
    document.addEventListener("mouseout", (e) => {
      const h = handlersFor(e);
      if (!h) return;
      h.enter.cancel();
      h.leave();
    });
  }
}
