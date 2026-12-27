import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    this.onPopState = () => this.selectFromHash({ scroll: true })
    window.addEventListener("popstate", this.onPopState)

    this.element.classList.add("is-chapter-tabs-ready")
    if (!this.selectFromHash({ scroll: true })) this.show(0)
  }

  disconnect() {
    window.removeEventListener("popstate", this.onPopState)
  }

  select(event) {
    if (event) event.preventDefault()

    const index = Number(event?.params.index)
    if (Number.isNaN(index)) return

    this.show(index, { push: true, focus: true })
    if (event?.params.scroll) this.scrollToChapters()
  }

  keydown(event) {
    const keys = ["ArrowLeft", "ArrowRight", "Home", "End"]
    if (!keys.includes(event.key)) return

    event.preventDefault()
    const current = this.tabTargets.indexOf(event.currentTarget)
    if (current === -1) return

    const lastIndex = this.tabTargets.length - 1
    let next = current

    if (event.key === "ArrowRight") next = current === lastIndex ? 0 : current + 1
    if (event.key === "ArrowLeft") next = current === 0 ? lastIndex : current - 1
    if (event.key === "Home") next = 0
    if (event.key === "End") next = lastIndex

    this.show(next, { push: true, focus: true })
  }

  show(index, { push = false, focus = false } = {}) {
    const panel = this.panelTargets[index]
    if (!panel) return

    this.panelTargets.forEach((target, panelIndex) => {
      const active = panelIndex === index
      target.classList.toggle("is-active", active)
      target.hidden = !active
    })

    this.tabTargets.forEach((tab, tabIndex) => {
      if (tabIndex === index) tab.setAttribute("aria-current", "true")
      else tab.removeAttribute("aria-current")
    })

    if (push && window.location.hash !== `#${panel.id}`) {
      window.history.pushState({ guideChapter: index }, "", `#${panel.id}`)
    }

    if (focus) this.tabTargets[index].focus({ preventScroll: true })
  }

  selectFromHash({ scroll = false } = {}) {
    const id = decodeURIComponent(window.location.hash.slice(1))
    if (!id) return false

    const target = document.getElementById(id)
    if (!target) return false

    const panel = target.closest('[data-guide-chapter-target="panel"]')
    if (!panel) return false

    const index = this.panelTargets.indexOf(panel)
    if (index === -1) return false

    this.show(index)
    if (scroll) target.scrollIntoView({ block: "start" })
    return true
  }

  scrollToChapters() {
    const chapters = this.element.querySelector(".guide-chapters")
    if (!chapters) return

    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    chapters.scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" })
  }
}
