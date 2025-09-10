require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'email normalization' do
    it 'strips spaces and downcases email_address' do
      user = create(:user, email_address: '  Test@Example.COM  ', password: 'secret123')
      expect(user.email_address).to eq('test@example.com')
    end
  end

  describe 'password authentication' do
    it 'authenticates with the correct password' do
      user = create(:user, password: 'secret123')
      expect(user.authenticate('secret123')).to eq(user)
    end

    it 'does not authenticate with an incorrect password' do
      user = create(:user, password: 'secret123')
      expect(user.authenticate('wrongpass')).to be_falsey
    end
  end

  describe 'associations' do
    it 'destroys dependent sessions when user is destroyed' do
      user = create(:user)
      user.sessions.create!(user_agent: 'RSpec', ip_address: '127.0.0.1')
      expect { user.destroy }.to change(Session, :count).by(-1)
    end
  end
end
