class Client < ApplicationRecord
    before_validation :normalize_data
  
    validates :name, :address, :city, :state, :cep, :phone, :cpf, presence: true
  
    validates :cpf, uniqueness: { case_sensitive: false },
                    format: { with: /\A\d{11}\z/, message: 'inválido' }
  
    validates :phone, format: { with: /\A\d{11}\z/, message: 'inválido' }
  
    validates :cep, format: { with: /\A\d{8}\z/, message: 'inválido' }
  
    def formatted_phone
      "(#{phone[0..1]}) #{phone[2..6]}-#{phone[7..10]}"
    end
  
    def formatted_cpf
      cpf.gsub(/(\d{3})(\d{3})(\d{3})(\d{2})/, '\1.\2.\3-\4')
    end
  
    def formatted_cep
      cep.gsub(/(\d{5})(\d{3})/, '\1-\2')
    end

    after_commit :broadcast_dashboard_stats, on: [:create, :update, :destroy]
  
    private
  
    def normalize_data
      self.name   = name.presence&.titleize&.strip
      self.address = address.presence&.squish
      self.city   = city.presence&.titleize&.strip
      self.state  = state.presence&.upcase
      self.cep    = cep.to_s.gsub(/\D/, '') if cep.present?
      self.phone  = normalize_phone(phone)
      self.cpf    = cpf.to_s.gsub(/\D/, '') if cpf.present?
    end
  
    def normalize_phone(phone)
      digits = phone.to_s.gsub(/\D/, '')
      return if digits.blank?
  
      if digits.length == 10
        digits = digits[0..1] + "9" + digits[2..-1]
      end
  
      digits
    end

    def broadcast_dashboard_stats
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
  
      html = ApplicationController.render(
        partial: "dashboard/stats",
        locals: {
          total: total,
          duplicate_clients_count: duplicate_clients_count,
          by_state: by_state
        }
      )
  
      ActionCable.server.broadcast("clients_dashboard", {
        html: html,
        updated_at: Time.current.to_s
      })
    rescue => e
      Rails.logger.error("Failed to broadcast dashboard stats via ActionCable: #{e.class} #{e.message}")
    end
end  