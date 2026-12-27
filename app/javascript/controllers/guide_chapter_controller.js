import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]
  static values = {
    progressUrl: String,
    savedChapter: Number,
    savedStep: String
  }

  connect() {
    this.onPopState = () => this.selectFromHash({ scroll: true, persist: true })
    this.onScroll = () => this.queueVisibleSectionSave()
    this.onOutlineClick = (event) => this.rememberOutlineClick(event)
    this.onPageHide = () => this.flushOnPageHide()

    window.addEventListener("popstate", this.onPopState)
    window.addEventListener("scroll", this.onScroll, { passive: true })
    window.addEventListener("pagehide", this.onPageHide)
    this.element.addEventListener("click", this.onOutlineClick)

    if (!this.selectFromHash({ scroll: true, persist: true })) {
      if (!this.resumeFromProgress()) this.show(0)
    }
    this.element.classList.add("is-chapter-tabs-ready")
  }

  disconnect() {
    this.flushOnPageHide()
    clearTimeout(this.saveTimer)
    window.removeEventListener("popstate", this.onPopState)
    window.removeEventListener("scroll", this.onScroll)
    window.removeEventListener("pagehide", this.onPageHide)
    this.element.removeEventListener("click", this.onOutlineClick)
    if (this.scrollFrame) cancelAnimationFrame(this.scrollFrame)
  }

  select(event) {
    if (event) event.preventDefault()

    const index = Number(event?.params.index)
    if (Number.isNaN(index)) return

    this.show(index, { push: true, focus: true })
    this.rememberPosition(index, null)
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
    this.rememberPosition(next, null)
  }

  show(index, { push = false, focus = false } = {}) {
    const panel = this.panelTargets[index]
    if (!panel) return

    this.currentIndex = index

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

  selectFromHash({ scroll = false, persist = false } = {}) {
    const id = decodeURIComponent(window.location.hash.slice(1))
    if (!id) return false

    const target = document.getElementById(id)
    if (!target) return false

    const panel = target.closest('[data-guide-chapter-target="panel"]')
    if (!panel) return false

    const index = this.panelTargets.indexOf(panel)
    if (index === -1) return false

    const step = target === panel ? null : id
    this.show(index)
    if (scroll) target.scrollIntoView({ block: "start" })
    if (persist) this.rememberPosition(index, step)
    return true
  }

  resumeFromProgress() {
    const anchor = this.savedStepValue
    if (anchor) {
      const target = document.getElementById(anchor)
      const panel = target?.closest('[data-guide-chapter-target="panel"]')
      const index = panel ? this.panelTargets.indexOf(panel) : -1

      if (index !== -1) {
        this.show(index)
        target.scrollIntoView({ block: "start" })
        this.lastSavedKey = this.progressKey(index, anchor)
        return true
      }
    }

    const index = this.savedChapterValue
    if (this.panelTargets[index]) {
      this.show(index)
      this.lastSavedKey = this.progressKey(index, null)
      return true
    }

    return false
  }

  rememberOutlineClick(event) {
    const link = event.target.closest(".guide-outline a[href^='#']")
    if (!link) return

    const panel = link.closest('[data-guide-chapter-target="panel"]')
    const index = this.panelTargets.indexOf(panel)
    const id = decodeURIComponent(link.getAttribute("href").slice(1))
    if (index === -1 || !document.getElementById(id)) return

    this.rememberPosition(index, id)
  }

  queueVisibleSectionSave() {
    if (this.scrollFrame || Date.now() < (this.suppressScrollUntil || 0)) return

    this.scrollFrame = requestAnimationFrame(() => {
      this.scrollFrame = null
      if (Date.now() < (this.suppressScrollUntil || 0)) return
      this.saveVisibleSection()
    })
  }

  saveVisibleSection() {
    const panel = this.panelTargets[this.currentIndex]
    if (!panel) return

    const headerHeight = document.querySelector(".app-header")?.offsetHeight || 0
    const threshold = headerHeight + 48
    let currentHeading = null

    panel.querySelectorAll(".guide-prose h2[id], .guide-prose h3[id]").forEach((heading) => {
      if (heading.getBoundingClientRect().top <= threshold) currentHeading = heading
    })

    if (currentHeading) {
      this.rememberPosition(this.currentIndex, currentHeading.id, currentHeading.id)
    } else if (panel.getBoundingClientRect().top <= window.innerHeight * 0.5) {
      this.rememberPosition(this.currentIndex, null, panel.id)
    }
  }

  rememberPosition(chapter, step, hashId = null) {
    const key = this.progressKey(chapter, step)
    if (key !== this.lastSavedKey) {
      this.lastSavedKey = key
      this.queueSaveProgress(chapter, step)
    }

    if (hashId && window.location.hash !== `#${hashId}`) {
      window.history.replaceState({ guideChapter: chapter }, "", `#${hashId}`)
    }
  }

  progressKey(chapter, step) {
    return `${chapter}:${step || ""}`
  }

  queueSaveProgress(chapter, step) {
    this.pendingSave = { chapter, step }
    clearTimeout(this.saveTimer)
    this.saveTimer = setTimeout(() => this.flushPendingSave(), 200)
  }

  flushPendingSave() {
    if (this.saveInFlight || !this.pendingSave) return

    clearTimeout(this.saveTimer)
    this.saveTimer = null

    const { chapter, step } = this.pendingSave
    this.pendingSave = null
    this.saveInFlight = true

    this.saveProgress(chapter, step).finally(() => {
      this.saveInFlight = false
      if (this.pendingSave) this.flushPendingSave()
    })
  }

  flushOnPageHide() {
    clearTimeout(this.saveTimer)
    this.saveTimer = null
    if (!this.pendingSave) return

    const { chapter, step } = this.pendingSave
    this.pendingSave = null
    this.saveProgress(chapter, step)
  }

  saveProgress(chapter, step) {
    if (!this.hasProgressUrlValue) return Promise.resolve()

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const headers = { "Content-Type": "application/json", "Accept": "application/json" }
    if (token) headers["X-CSRF-Token"] = token

    return fetch(this.progressUrlValue, {
      method: "PATCH",
      headers,
      body: JSON.stringify({ chapter, step }),
      keepalive: true
    }).catch(() => {})
  }

  scrollToChapters() {
    const chapters = this.element.querySelector(".guide-chapters")
    if (!chapters) return

    this.suppressScrollUntil = Date.now() + 800
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    chapters.scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" })
  }
}
