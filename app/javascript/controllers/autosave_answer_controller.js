import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "preview"]

  connect() {
    this.lastSubmittedValue = this.fieldTarget.value
    this.submitting = false
    this.pending = false
    this.timeoutId = null
    this.syncPreview()
  }

  disconnect() {
    if (this.timeoutId) clearTimeout(this.timeoutId)
  }

  queue() {
    if (this.timeoutId) clearTimeout(this.timeoutId)
    this.timeoutId = setTimeout(() => this.submit(), 500)
  }

  submitNow() {
    if (this.timeoutId) clearTimeout(this.timeoutId)
    this.submit()
  }

  focusField() {
    this.fieldTarget.focus()
  }

  syncPreview() {
    if (!this.hasPreviewTarget) return

    const value = this.fieldTarget.value.trim()
    this.previewTarget.textContent = value.length > 0 ? value : "-"
  }

  onSubmitEnd() {
    this.submitting = false
    if (!this.pending) return

    this.pending = false
    if (this.fieldTarget.value !== this.lastSubmittedValue) this.submit()
  }

  submit() {
    const currentValue = this.fieldTarget.value
    if (currentValue === this.lastSubmittedValue) return

    if (this.submitting) {
      this.pending = true
      return
    }

    this.submitting = true
    this.lastSubmittedValue = currentValue
    this.element.requestSubmit()
  }
}
