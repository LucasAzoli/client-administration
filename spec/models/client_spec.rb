require 'rails_helper'

RSpec.describe Client, type: :model do
  describe "validations" do
    subject { build(:client) }

    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:address) }
    it { should validate_presence_of(:city) }
    it { should validate_presence_of(:state) }
    it { should validate_presence_of(:cep) }
    it { should validate_presence_of(:phone) }
    it { should validate_presence_of(:cpf) }

    it { should validate_uniqueness_of(:cpf).case_insensitive }

    it "rejects invalid CPF format" do
      client = build(:client, cpf: "12345678")
      expect(client).to be_invalid
    end

    it "accepts valid CPF format (digits only)" do
      client = build(:client, cpf: "12345678901")
      expect(client).to be_valid
    end

    it "rejects invalid phone" do
      client = build(:client, phone: "12345")
      expect(client).to be_invalid
    end

    it "accepts valid phone (11 digits)" do
      client = build(:client, phone: "11987654321")
      expect(client).to be_valid
    end

    it "rejects invalid CEP" do
      client = build(:client, cep: "12345")
      expect(client).to be_invalid
    end

    it "accepts valid CEP (8 digits)" do
      client = build(:client, cep: "12345678")
      expect(client).to be_valid
    end
  end

  describe "normalization and formatting" do
    it "normalizes and provides formatted helpers" do
      client = create(:client,
        name: " joão da silva ",
        city: " sao paulo ",
        state: "sp",
        cep: "36026500",
        phone: "1180843025",
        cpf: "07102029824"
      )

      expect(client.name).to eq("João Da Silva")
      expect(client.city).to eq("Sao Paulo")
      expect(client.state).to eq("SP")
      expect(client.cep).to eq("36026500")
      expect(client.phone).to eq("11980843025")
      expect(client.cpf).to eq("07102029824")

      expect(client.formatted_cep).to eq("36026-500")
      expect(client.formatted_phone).to eq("(11) 98084-3025")
      expect(client.formatted_cpf).to eq("071.020.298-24")
    end
  end
end
