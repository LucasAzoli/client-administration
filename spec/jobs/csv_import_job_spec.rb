require 'rails_helper'

RSpec.describe CsvImportJob, type: :job do
  let(:csv_content) do
    <<~CSV
      name,address,city,state,cep,phone,cpf
      João Silva,Rua das Flores 123,São Paulo,SP,01234567,11987654321,12345678901
      Maria Santos,Avenida Paulista 1000,São Paulo,SP,01310100,11999888777,98765432109
    CSV
  end

  let(:temp_file) do
    file = Tempfile.new(['test', '.csv'])
    file.write(csv_content)
    file.rewind
    file
  end

  after do
    temp_file.close
    temp_file.unlink
  end

  describe '#perform' do
    it 'creates clients from CSV data' do
      expect {
        CsvImportJob.perform_now(temp_file.path)
      }.to change(Client, :count).by(2)
    end

    it 'creates clients with correct attributes' do
      CsvImportJob.perform_now(temp_file.path)
      
      joao = Client.find_by(name: 'João Silva')
      expect(joao).to be_present
      expect(joao.address).to eq('Rua das Flores 123')
      expect(joao.city).to eq('São Paulo')
      expect(joao.state).to eq('SP')
      expect(joao.cep).to eq('01234567')
      expect(joao.phone).to eq('11987654321')
      expect(joao.cpf).to eq('12345678901')

      maria = Client.find_by(name: 'Maria Santos')
      expect(maria).to be_present
      expect(maria.address).to eq('Avenida Paulista 1000')
      expect(maria.city).to eq('São Paulo')
      expect(maria.state).to eq('SP')
      expect(maria.cep).to eq('01310100')
      expect(maria.phone).to eq('11999888777')
      expect(maria.cpf).to eq('98765432109')
    end

    it 'handles invalid CSV data gracefully' do
      invalid_csv = <<~CSV
        name,address,city,state,cep,phone,cpf
        Invalid Client,,,SP,invalid_cep,invalid_phone,invalid_cpf
      CSV

      invalid_file = Tempfile.new(['invalid', '.csv'])
      invalid_file.write(invalid_csv)
      invalid_file.rewind

      expect {
        CsvImportJob.perform_now(invalid_file.path)
      }.not_to change(Client, :count)

      invalid_file.close
      invalid_file.unlink
    end

    it 'skips duplicate CPF entries' do
      create(:client, cpf: '12345678901')

      expect {
        CsvImportJob.perform_now(temp_file.path)
      }.to change(Client, :count).by(1)

      expect(Client.where(cpf: '12345678901').count).to eq(1)
    end

    it 'processes the CSV file successfully' do
      expect {
        CsvImportJob.perform_now(temp_file.path)
      }.not_to raise_error
    end
  end
end
