class Client < ApplicationRecord
    before_validation :normalize_data
  
    STATES = {
      'AC' => 'Acre',
      'AL' => 'Alagoas', 
      'AP' => 'Amapá',
      'AM' => 'Amazonas',
      'BA' => 'Bahia',
      'CE' => 'Ceará',
      'DF' => 'Distrito Federal',
      'ES' => 'Espírito Santo',
      'GO' => 'Goiás',
      'MA' => 'Maranhão',
      'MT' => 'Mato Grosso',
      'MS' => 'Mato Grosso do Sul',
      'MG' => 'Minas Gerais',
      'PA' => 'Pará',
      'PB' => 'Paraíba',
      'PR' => 'Paraná',
      'PE' => 'Pernambuco',
      'PI' => 'Piauí',
      'RJ' => 'Rio de Janeiro',
      'RN' => 'Rio Grande do Norte',
      'RS' => 'Rio Grande do Sul',
      'RO' => 'Rondônia',
      'RR' => 'Roraima',
      'SC' => 'Santa Catarina',
      'SP' => 'São Paulo',
      'SE' => 'Sergipe',
      'TO' => 'Tocantins'
    }.freeze

    STATE_NORMALIZATIONS = {
      'amapa' => 'AC',
      'amapá' => 'AC',
      'ceara' => 'CE',
      'ceará' => 'CE',
      'espirito santo' => 'ES',
      'espírito santo' => 'ES',
      'goias' => 'GO',
      'goiás' => 'GO',
      'maranhao' => 'MA',
      'maranhão' => 'MA',
      'mato grosso do sul' => 'MS',
      'minas gerais' => 'MG',
      'para' => 'PA',
      'pará' => 'PA',
      'paraiba' => 'PB',
      'paraíba' => 'PB',
      'parana' => 'PR',
      'paraná' => 'PR',
      'pernambuco' => 'PE',
      'piaui' => 'PI',
      'piauí' => 'PI',
      'rio de janeiro' => 'RJ',
      'rio grande do norte' => 'RN',
      'rio grande do sul' => 'RS',
      'rondonia' => 'RO',
      'rondônia' => 'RO',
      'roraima' => 'RR',
      'santa catarina' => 'SC',
      'sao paulo' => 'SP',
      'são paulo' => 'SP',
      'sergipe' => 'SE',
      'tocantins' => 'TO',
      'acre' => 'AC',
      'alagoas' => 'AL',
      'amazonas' => 'AM',
      'bahia' => 'BA',
      'distrito federal' => 'DF',
      'mato grosso' => 'MT'
    }.freeze
  
    validates :name, :address, :city, :state, :cep, :phone, :cpf, presence: true
  
    validates :cpf, uniqueness: { case_sensitive: false },
                    format: { with: /\A\d{11}\z/, message: 'inválido' }
  
    validates :phone, format: { with: /\A\d{11}\z/, message: 'inválido' }
  
    validates :cep, format: { with: /\A\d{8}\z/, message: 'inválido' }
    
    validates :state, inclusion: { in: STATES.keys, message: 'inválido' }
  
    def formatted_phone
      "(#{phone[0..1]}) #{phone[2..6]}-#{phone[7..10]}"
    end
  
    def formatted_cpf
      cpf.gsub(/(\d{3})(\d{3})(\d{3})(\d{2})/, '\1.\2.\3-\4')
    end
  
    def formatted_cep
      cep.gsub(/(\d{5})(\d{3})/, '\1-\2')
    end

    def state_name
      STATES[state]
    end

    def self.state_options
      STATES.map { |key, value| [value, key] }
    end

    after_commit :broadcast_dashboard_stats, on: [:create, :update, :destroy]
  
    private
  
    def normalize_data
      self.name   = normalize_name(name)
      self.address = address.presence&.squish
      self.city   = city.presence&.titleize&.strip
      self.cep    = cep.to_s.gsub(/\D/, '') if cep.present?
      self.phone  = normalize_phone(phone)
      self.cpf    = cpf.to_s.gsub(/\D/, '') if cpf.present?
      
      if state.present?
        normalized_state = normalize_state(state)
        self.state = normalized_state if normalized_state
      end
    end
  
    def normalize_name(name_input)
      return nil if name_input.blank?
      
      cleaned_name = name_input.to_s.strip
      
      titles = [
        /\b(sra\.?|senhora)\b/i,
        /\b(sr\.?|senhor)\b/i,
        /\b(dra\.?|doutora)\b/i,
        /\b(dr\.?|doutor)\b/i,
        /\b(srta\.?|senhorita)\b/i,
        /\b(prof\.?|professor|professora)\b/i,
        /\b(eng\.?|engenheiro|engenheira)\b/i
      ]
      
      titles.each do |title_pattern|
        cleaned_name = cleaned_name.gsub(title_pattern, '').strip
      end
      
      cleaned_name = cleaned_name.gsub(/^\.+\s*/, '').gsub(/\s*\.+\s*/, ' ').squish
      
      cleaned_name.titleize
    end

    def normalize_state(state_input)
      return nil if state_input.blank?
      
      cleaned_state = state_input.to_s.strip.downcase
      
      cleaned_state = cleaned_state.gsub(/[áàâãä]/, 'a')
                                   .gsub(/[éèêë]/, 'e')
                                   .gsub(/[íìîï]/, 'i')
                                   .gsub(/[óòôõö]/, 'o')
                                   .gsub(/[úùûü]/, 'u')
                                   .gsub(/[ç]/, 'c')
      
      if cleaned_state.length == 2
        sigla = cleaned_state.upcase
        return sigla if STATES.key?(sigla)
      end
      
      normalized_sigla = STATE_NORMALIZATIONS[cleaned_state]
      return normalized_sigla if normalized_sigla
      
      STATES.each do |sigla, nome|
        nome_sem_acentos = nome.downcase.gsub(/[áàâãä]/, 'a')
                                      .gsub(/[éèêë]/, 'e')
                                      .gsub(/[íìîï]/, 'i')
                                      .gsub(/[óòôõö]/, 'o')
                                      .gsub(/[úùûü]/, 'u')
                                      .gsub(/[ç]/, 'c')
        return sigla if nome_sem_acentos == cleaned_state
      end
      
      nil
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