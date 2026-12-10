import { Controller } from "@hotwired/stimulus"

// Little leaves and sparkles bursting out of an element, for small celebrations.
// - As a controller: data-controller="burst" bursts once when the element appears
//   (the expert badge of the crop page's learning path, components/_learning_path).
// - As a function: task_done_controller.js imports burst() for the tick of a task.
// Styles: .sm-burst in components/_task_done.scss. Nothing bursts with "reduce motion" on.
const BITS = 12 // how many leaves and sparkles

export function burst(origin) {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

  const cloud = document.createElement("span")
  cloud.className = "sm-burst"
  cloud.setAttribute("aria-hidden", "true")

  for (let i = 0; i < BITS; i++) {
    const bit = document.createElement("span")
    bit.className = `sm-burst__bit sm-burst__bit--${i % 3}` // 3 kinds: leaf, lime sparkle, orange sparkle
    bit.style.setProperty("--angle", `${(360 / BITS) * i + Math.random() * 20}deg`)
    bit.style.setProperty("--distance", `${28 + Math.random() * 22}px`)
    cloud.appendChild(bit)
  }
  origin.appendChild(cloud)
}

export default class extends Controller {
  connect() {
    burst(this.element)
  }
}
