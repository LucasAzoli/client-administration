class CsvImportJob < ApplicationJob
  queue_as :default

  def perform(csv_file_path)
    require 'csv'
    
    Rails.logger.info "=== CSV IMPORT JOB STARTED ==="
    Rails.logger.info "File path: #{csv_file_path}"
    Rails.logger.info "File exists: #{File.exist?(csv_file_path)}"
    Rails.logger.info "File size: #{File.size(csv_file_path) if File.exist?(csv_file_path)}"
    
    import_count = 0
    error_count = 0
    
    begin
      unless File.exist?(csv_file_path)
        Rails.logger.error "CSV file not found: #{csv_file_path}"
        return
      end
      
      CSV.foreach(csv_file_path, headers: true) do |row|
        begin
          raw_attributes = {
            name: row['Nome'] || row['name'],
            address: row['Endereço'] || row['address'],
            city: row['Cidade'] || row['city'],
            state: row['Estado'] || row['state'],
            cep: row['CEP'] || row['cep'],
            phone: row['Telefone'] || row['phone'],
            cpf: row['CPF'] || row['cpf']
          }
          
          client_attributes = normalize_client_data(raw_attributes)
          
          next if client_attributes.values.any?(&:blank?)
          
          next if Client.exists?(cpf: client_attributes[:cpf])
          
          client = Client.new(client_attributes)
          
          if client.save
            import_count += 1
            Rails.logger.info "Imported client: #{client.name}"
          else
            error_count += 1
            Rails.logger.error "Failed to import client: #{client.name} - #{client.errors.full_messages.join(', ')}"
          end
        rescue => e
          error_count += 1
          Rails.logger.error "Error importing row: #{e.message}"
        end
      end
      
      Rails.logger.info "=== CSV IMPORT COMPLETED ==="
      Rails.logger.info "Imported: #{import_count}, Errors: #{error_count}"
      
    rescue => e
      Rails.logger.error "Fatal error during CSV import: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
    ensure
      if File.exist?(csv_file_path)
        File.delete(csv_file_path)
        Rails.logger.info "Cleaned up temporary file: #{csv_file_path}"
      end
    end
  end

  private

  def normalize_client_data(raw_attributes)
    {
      name: raw_attributes[:name]&.strip&.titleize,
      address: raw_attributes[:address]&.strip,
      city: raw_attributes[:city]&.strip&.titleize,
      state: raw_attributes[:state]&.strip&.upcase,
      cep: normalize_cep(raw_attributes[:cep]),
      phone: normalize_phone(raw_attributes[:phone]),
      cpf: normalize_cpf(raw_attributes[:cpf])
    }
  end

  def normalize_cep(cep)
    return nil if cep.blank?
    digits = cep.to_s.gsub(/\D/, '')
    digits.length == 8 ? digits : nil
  end

  def normalize_phone(phone)
    return nil if phone.blank?
    digits = phone.to_s.gsub(/\D/, '')
    
    if digits.length == 10
      digits = digits[0..1] + "9" + digits[2..-1]
    elsif digits.length == 11
      digits
    else
      nil
    end
  end

  def normalize_cpf(cpf)
    return nil if cpf.blank?
    digits = cpf.to_s.gsub(/\D/, '')
    
    if digits.length < 11
      digits = digits.rjust(11, '0')
    elsif digits.length > 11
      digits = digits[0..10]
    end
    
    digits.length == 11 ? digits : nil
  end
end
