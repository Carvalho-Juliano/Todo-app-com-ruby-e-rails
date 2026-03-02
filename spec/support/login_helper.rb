module LoginHelper
  def login_as(user)
    visit new_session_path
    fill_in "Email", with: user.email_address
    fill_in "Password", with: user.password
    click_button "Logar"
  end

  def logout_user(user)
    expect(page).to have_content("Logout")
    click_button("Logout")
    expect(page).to have_content("Sign in")
  end
end
