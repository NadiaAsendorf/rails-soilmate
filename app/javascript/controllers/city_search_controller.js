import { Controller } from "@hotwired/stimulus"

// City field with a drop list of suggestions (app/views/components/_city_field.html.erb).
// As the user types, it asks our server (/cities?q=...) for matching cities around the
// world and lists them under the field. Picking one fills in the city, its coordinates and its
// country (the space's region).
// Keyboard: arrow keys move through the list, Enter picks, Escape closes.
export default class extends Controller {
  static targets = ["input", "list", "latitude", "longitude", "countryCode", "countryName"]
  static values = { url: String }

  // Runs on every key typed. Waits until the user stops typing for 300 ms, then searches,
  // so we don't send one request per letter.
  search() {
    // The city was changed by hand, so the old coordinates and country no longer match it
    this.latitudeTarget.value = ""
    this.longitudeTarget.value = ""
    this.countryCodeTarget.value = ""
    this.countryNameTarget.value = ""

    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.fetchCities(), 300)
  }

  // Asks the server for cities matching what was typed and shows them
  async fetchCities() {
    const query = this.inputTarget.value.trim()
    if (query.length < 2) return this.close()

    const response = await fetch(`${this.urlValue}?q=${encodeURIComponent(query)}`, {
      headers: { Accept: "application/json" }
    })
    if (!response.ok) return this.close()

    this.cities = await response.json()
    this.showList()
  }

  // Builds one list item per city and opens the list
  showList() {
    this.listTarget.innerHTML = ""
    this.activeIndex = -1
    if (this.cities.length === 0) return this.close()

    this.cities.forEach((city, index) => {
      const item = document.createElement("li")
      item.id = `${this.listTarget.id}-${index}`
      item.className = "sm-city__option"
      item.setAttribute("role", "option")
      item.textContent = city.label
      // mousedown (not click) so the field doesn't lose focus and close the list first
      item.addEventListener("mousedown", (event) => {
        event.preventDefault()
        this.choose(index)
      })
      this.listTarget.append(item)
    })

    this.listTarget.hidden = false
    this.inputTarget.setAttribute("aria-expanded", "true")
  }

  // Keyboard support while the list is open
  navigate(event) {
    if (this.listTarget.hidden) return

    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.highlight(Math.min(this.activeIndex + 1, this.cities.length - 1))
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.highlight(Math.max(this.activeIndex - 1, 0))
    } else if (event.key === "Enter" && this.activeIndex >= 0) {
      event.preventDefault() // pick the city instead of submitting the form
      this.choose(this.activeIndex)
    } else if (event.key === "Escape") {
      this.close()
    }
  }

  // Marks one city as the active one (for the keyboard and screen readers)
  highlight(index) {
    this.activeIndex = index
    Array.from(this.listTarget.children).forEach((item, i) => {
      item.setAttribute("aria-selected", i === index)
      if (i === index) item.scrollIntoView({ block: "nearest" })
    })
    this.inputTarget.setAttribute("aria-activedescendant", `${this.listTarget.id}-${index}`)
  }

  // Fills in the chosen city and its coordinates, then closes the list
  choose(index) {
    const city = this.cities[index]
    this.inputTarget.value = city.city
    this.latitudeTarget.value = city.latitude
    this.longitudeTarget.value = city.longitude
    this.countryCodeTarget.value = city.country_code || ""
    this.countryNameTarget.value = city.country_name || ""
    this.close()
  }

  // Hides the list (also runs when the field loses focus)
  close() {
    this.listTarget.hidden = true
    this.inputTarget.setAttribute("aria-expanded", "false")
    this.inputTarget.removeAttribute("aria-activedescendant")
  }

  // Stimulus calls this when the field leaves the page: stop a pending search
  disconnect() {
    clearTimeout(this.timer)
  }
}
