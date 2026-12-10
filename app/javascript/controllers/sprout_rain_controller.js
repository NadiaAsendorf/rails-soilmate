import { Controller } from "@hotwired/stimulus"

// "Got it" on a lesson of the crop page's learning path (components/_learning_path):
// little 🌱 rain down the whole screen. The form is sent at once (no waiting); the page reloads
// with Turbo's morph, which only touches <body>, so the rain lives next to it in <html> and keeps
// falling while the page updates underneath. Styles: components/_learning_path.scss.
// Nothing falls with "reduce motion" switched on.
const SPROUTS = 26 // how many fall
const LONGEST_MS = 2600 // the slowest one has landed by then; the rain is removed

export default class extends Controller {
  rain() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const cloud = document.createElement("div")
    cloud.className = "sm-sprout-rain"
    cloud.setAttribute("aria-hidden", "true")

    for (let i = 0; i < SPROUTS; i++) {
      const sprout = document.createElement("span")
      sprout.className = "sm-sprout-rain__drop"
      sprout.textContent = "🌱"
      // Each one has its own place, size, speed, start and spin
      sprout.style.setProperty("--left", `${Math.random() * 100}vw`)
      sprout.style.setProperty("--size", `${1.1 + Math.random() * 1.3}rem`)
      sprout.style.setProperty("--fall", `${1200 + Math.random() * 1000}ms`)
      sprout.style.setProperty("--delay", `${Math.random() * 400}ms`)
      sprout.style.setProperty("--spin", `${Math.random() * 120 - 60}deg`)
      cloud.appendChild(sprout)
    }

    document.documentElement.appendChild(cloud)
    setTimeout(() => cloud.remove(), LONGEST_MS)
  }
}
