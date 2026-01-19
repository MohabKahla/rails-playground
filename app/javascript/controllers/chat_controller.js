import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="chat"
export default class extends Controller {
  static targets = ["messages", "logs", "input"]

  connect() {
    this.scrollToBottom()
    this.scrollLogsToBottom()
  }

  // Called after messages are updated
  messagesTargetConnected() {
    this.scrollToBottom()
  }

  // Called after logs are updated
  logsTargetConnected() {
    this.scrollLogsToBottom()
  }

  // Clear input after form submission
  clearInput(event) {
    // Only clear on successful submission
    if (event.detail.success !== false) {
      if (this.hasInputTarget) {
        this.inputTarget.value = ""
      }
    }
  }

  scrollToBottom() {
    if (this.hasMessagesTarget) {
      this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    }
  }

  scrollLogsToBottom() {
    if (this.hasLogsTarget) {
      this.logsTarget.scrollTop = this.logsTarget.scrollHeight
    }
  }
}
