FactoryBot.define do
  factory :client do
    name    { Faker::Name.name }
    address { Faker::Address.street_address }
    city    { Faker::Address.city }
    state   { Client::STATES.keys.sample }
    cep { Faker::Number.number(digits: 8).to_s }
    phone { Faker::Number.number(digits: 11).to_s }
    cpf { Faker::Number.number(digits: 11).to_s } 
  end
end
