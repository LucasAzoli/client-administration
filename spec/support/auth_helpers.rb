module AuthHelpers
  def sign_in(user = create(:user))
    new_session = user.sessions.create!(user_agent: "RSpec", ip_address: "127.0.0.1")
    cookies.signed[:session_id] = { value: new_session.id }
    new_session
  end

  def sign_out
    cookies.delete(:session_id)
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :controller
  config.include AuthHelpers, type: :request
end


