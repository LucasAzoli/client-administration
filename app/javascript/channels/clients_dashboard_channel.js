import { createConsumer } from "@rails/actioncable"

const consumer = createConsumer()

consumer.subscriptions.create("ClientsDashboardChannel", {
  connected() {
  },

  disconnected() {
  },

  rejected() {
  },

  received(data) {
    if (data.html) {
      const container = document.getElementById("clients_stats")
      if (container) {
        container.innerHTML = data.html
      }
    }
  }
})
