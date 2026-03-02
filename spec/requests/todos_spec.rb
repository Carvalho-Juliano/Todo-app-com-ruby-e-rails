require "rails_helper"

RSpec.describe "Todo", type: :request do
  let(:user) { create(:user) }

  describe "POST /todos" do
    # login/new session => spec/suport/auth_helper.rb
    context "como usuário autenticado" do
      before { sign_in(user) }
      it "cria uma tarefa no banco" do
        expect {
          post todos_path, params: {
            todo: attributes_for(:todo)
          }
        }.to change(Todo, :count).by(1)

        todo = Todo.last

        expect(todo.user).to eq(user)
        expect(response).to redirect_to(todo)
      end

      it "return 422 caso usuário tente cadastrar dados inválidos" do
        # title só deve aceitar string
        post todos_path, params: { todo: { title: 12312312 } }

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "como usuário NÃO autenticado" do
      it "retorna 302 e não altera o registro" do
        expect {
          post todos_path, params: {
            todo: attributes_for(:todo)
          }
        }.not_to change(Todo, :count)

        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "GET /todos" do
    context "como usuário autenticado" do
      it "acessando a rota todos#index" do
        post session_url, params: {
          email_address: user.email_address,
          password: "123456"
        }
        get todos_path
        expect(response).to have_http_status(:ok)
      end
    end

    context "como usuário não autenticado" do
      it "acessando a rota todos#index e sendo redirecionado para session/new" do
        get todos_path
        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "GET /todo/:id" do
    context "acessando a rota todos#show com usuário autenticado" do
      let(:todo) { create(:todo, user: user) }
      before { sign_in(user) }

      it "obtendo uma tarefa" do
        get todo_path(todo)
        expect(response).to have_http_status(:ok)
      end
    end

    context "acessando a rota todos#show como usuário não autenticado" do
      let(:todo) { create(:todo, user: user) }
      it "falhando ao obter uma tarefa(redirecionando para session#new)" do
        get todo_path(todo)
        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "DELETE /todo/:id" do
    context "como usuário autenticado" do
      let!(:todo) { create(:todo, user: user) }

      before { sign_in(user) }

      it "remove a tarefa" do
        # delete todo_path(todo)
        expect {
          delete todo_path(todo)
        }.to change(Todo, :count).by(-1)
        expect(response).to have_http_status(:see_other)
        expect(response).to redirect_to(todos_path)
      end
    end

    context "como usuário não autenticado" do
      let!(:todo) { create(:todo, user: user) }

      it "redireciona para login e não removea terafa" do
        expect {
          delete todo_path(todo)
        }.not_to change(Todo, :count)
        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "quando tenta deletar terafa de outro usuário" do
      let(:other_user) { create(:user) }
      let!(:todo) { create(:todo, user: other_user) }

      before { sign_in(user) }

      it "retorna 404 e não remove a tarefa" do
        expect {
          delete todo_path(todo)
        }.not_to change(Todo, :count)

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /todos/:id" do
    context "com usuário autenticado" do
      let!(:todo) { create(:todo, user: user) }
      before { sign_in(user) }

      it "atualiza dados(title) de uma tarefa" do
        expect {
          patch todo_path(todo), params: {
            todo: { title: "ATUALIZADA" }
          }
        }.to change { todo.reload.title }
          .from(todo.title)
          .to("ATUALIZADA")

        expect(response).to redirect_to(todo_path(todo))
        expect(response).to have_http_status(:found)
      end
    end

    context "com usuário não autenticado" do
      let!(:todo) { create(:todo) }

      it "redireciona para o login" do
        patch todo_path(todo), params: {
          todo: { title: "HACK" }
        }

        expect(response).to redirect_to(new_session_path)
      end
    end

    context "quando tenta atualizar a tarefa de outro usuario" do
      let(:other_user) { create(:user) }
      let!(:todo) { create(:todo, user: other_user) }

      before { sign_in(user) }

      it "retorna 404 e não altera o registro" do
        expect {
          patch todo_path(todo), params: {
            todo: { title: "HACK" }
          }
        }.not_to change { todo.reload.title }

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
