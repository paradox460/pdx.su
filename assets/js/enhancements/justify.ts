import { justify } from "justif";
import { hyphenateEnUS } from "justif/hyphenate/en-us";

const proseSelector = "article#content :is(p, li, dd)";

/**
 * Applies Justif to prose the stylesheet marks as justified. CSS stays the
 * single source of truth: elements whose computed text-align isn't `justify`
 * are left native. `onRelayout` runs at most once per frame after Justif
 * re-lays out any paragraph.
 */
export default function justifyProse(onRelayout: () => void): void {
  const paragraphs = [
    ...document.querySelectorAll<HTMLElement>(proseSelector),
  ].filter((el) => getComputedStyle(el).textAlign === "justify");
  if (paragraphs.length === 0) return;

  let frame = 0;
  justify(paragraphs, {
    hyphenate: hyphenateEnUS,
    onRelayout: () => {
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(onRelayout);
    },
  });
}
