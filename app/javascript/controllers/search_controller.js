import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.timeout = null
  }

  update(event) {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }

    this.timeout = setTimeout(() => {
      this.search(event.target.value)
    }, 500)
  }

  search(query) {
    const url = new URL(window.location.href)
    url.searchParams.set('query', query)
    window.location.href = url.toString()
  }
}
