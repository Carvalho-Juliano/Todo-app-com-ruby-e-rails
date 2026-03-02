require "rails_helper"

RSpec.describe "Session", type: :request do
  let(:user) { create(:user) }

  describe "POST /session" do
    context "com credenciais válidas" do
      it "cria uma sessão e redireciona para a todos#index" do
        expect {
          post session_url, params: {
            email_address: user.email_address,
            password: user.password
          }
        }.to change(Session, :count).by(1)
        expect(response).to redirect_to(todos_path)
        expect(response.cookies["session_id"]).to be_present
      end
    end

    context "com credenciais inválidas" do
      it "não cria uma sessão e renderiza o login novamente" do
        expect {
          post session_url, params: {
            email_address: user.email_address,
            password: "wrong"
          }
        }.not_to change(Session, :count)
        expect(response).to redirect_to(new_session_path)
        expect(response.cookies["session_id"]).to be_nil
      end
    end
  end

  describe "DELETE /session" do
    it "destrói a sessão e redireciona para o login" do
      expect {
        post session_url, params: {
          email_address: user.email_address,
          password: user.password
        }
      }.to change(Session, :count).by(1)

      expect {
        delete session_url
      }.to change(Session, :count).by(-1)

      expect(response).to redirect_to(new_session_path)
      expect(response.cookies["session_id"]).to be_nil
    end
  end
end
