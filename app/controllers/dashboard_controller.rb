class DashboardController < ApplicationController
    allow_unauthenticated_access only: %i[index]

    def index
      @stats = compute_stats
    end
  
    private
  
    def compute_stats
      total = Client.count
  
      duplicate_phones = Client.group(:phone)
                               .having("COUNT(*) > 1")
                               .pluck(:phone)
  
      duplicate_clients_count = if duplicate_phones.empty?
                                  0
                                else
                                  Client.where(phone: duplicate_phones).count
                                end
  
      by_state = Client.group(:state).order("count_all DESC").count
  
      {
        total: total,
        duplicate_clients_count: duplicate_clients_count,
        by_state: by_state
      }
    end
  end
  