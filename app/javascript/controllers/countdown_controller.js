import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { endsAt: String, autoNextUrl: String, questionPosition: Number }
  static targets = ["value"]

  connect() {
    this.autoTransitionTriggered = false
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  tick() {
    if (!this.hasEndsAtValue || !this.hasValueTarget) return

    const distance = new Date(this.endsAtValue).getTime() - Date.now()
    if (distance <= 0) {
      this.valueTarget.textContent = "00:00"
      this.triggerAutoNext()
      clearInterval(this.timer)
      return
    }

    const totalSeconds = Math.floor(distance / 1000)
    const minutes = String(Math.floor(totalSeconds / 60)).padStart(2, "0")
    const seconds = String(totalSeconds % 60).padStart(2, "0")
    this.valueTarget.textContent = `${minutes}:${seconds}`
  }

  triggerAutoNext() {
    if (!this.hasAutoNextUrlValue || this.autoTransitionTriggered) return
    this.autoTransitionTriggered = true

    const form = document.createElement("form")
    form.method = "post"
    form.action = this.autoNextUrlValue
    form.style.display = "none"

    form.appendChild(this.hiddenField("_method", "patch"))
    if (this.hasQuestionPositionValue) {
      form.appendChild(this.hiddenField("expected_question_position", String(this.questionPositionValue)))
    }

    const csrfToken = document.querySelector("meta[name='csrf-token']")?.content
    if (csrfToken) {
      form.appendChild(this.hiddenField("authenticity_token", csrfToken))
    }

    document.body.appendChild(form)
    form.submit()
  }

  hiddenField(name, value) {
    const input = document.createElement("input")
    input.type = "hidden"
    input.name = name
    input.value = value
    return input
  }
}
