module AuthHelpers
  def sign_in(user)
    post session_url, params: {
      email_address: user.email_address,
      password: "123456"
    }
  end
end
