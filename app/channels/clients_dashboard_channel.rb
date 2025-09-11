class ClientsDashboardChannel < ApplicationCable::Channel
    def subscribed
      stream_from "clients_dashboard"
    end
end
