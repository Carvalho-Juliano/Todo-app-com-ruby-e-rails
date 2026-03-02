require 'rails_helper'
RSpec.describe "Gerenciamento de tarefas", type: :system do
  let(:user) { create(:user) }

  before do
    # helper criado em spec/support/login_helper.rb
    login_as(user)
  end
  describe "Cria uma tarefa" do
    it "Como usuário autenticado" do
      visit todos_path
      expect(page).to have_content("Nova Tarefa")
      click_link("Nova Tarefa")

      fill_in "todo_title", with: "Estudar RSpec"
      fill_in "todo_comment", with: "Devo estudar os testes com RSpec"
      check "todo_status"
      fill_in "todo_date", with: Date.today.strftime("%Y-%m-%d")

      click_button "Create Todo"

      expect(page).to have_content("Tarefa criada com sucesso.")
      expect(page).to have_content("Estudar RSpec")
    end
  end

  describe "Remove uma tarefa da pagina todos#index", js: true do
    it "Remove um card de tarefa aceitando o alert" do
      todo = create(:todo, user: user, status: true)
      visit todos_path
      expect(page).to have_content(todo.title)
      accept_confirm do
        click_button "Deletar"
      end
      expect(page).not_to have_content(todo.title)
    end

    it "Remove uma tarefa na pagina todo#show" do
      todo = create(:todo, user: user)

      visit todos_path
      expect(page).to have_content(todo.title)
      within("#todo_#{todo.id}") do
        click_link "Ver"
      end
      accept_confirm do
        click_button "Deletar"
      end
      expect(page).to have_content("Tarefa removida com sucesso!")
    end

    it "Não aceita a remoção de um card de tarefa da pagina index" do
      todo = create(:todo, user: user, status: true)
      visit todos_path
      expect(page).to have_content(todo.title)
      dismiss_confirm do
        click_button "Deletar"
      end
      expect(page).to have_content(todo.title)
    end
  end

  describe "Editando uma terafa na pagina todos#index" do
    it "Edita uma terafa com sucesso" do
      todo = create(:todo, user: user)

      visit todos_path
      expect(page).to have_content(todo.title)

      within("#todo_#{todo.id}") do
        click_link "Ver"
      end

      expect(page).to have_link("Atualizar")
      click_link("Atualizar")

      fill_in "todo_title", with: ""
      fill_in "todo_title", with: "Estudar RSpec ATUALIZADO"
      expect {
        click_button "Update Todo"
      }.to change { todo.reload.title }
      .from(todo.title)
      .to("Estudar RSpec ATUALIZADO")

      expect(page).to have_content("Tarefa atualizada com sucesso!")
      expect(page).to have_content("Estudar RSpec ATUALIZADO")
    end
  end

  describe "Finalizando sessão no botao Logout" do
    it "Destruindo a sessão via Logout" do
      visit todos_path
      expect(page).to have_content("Logout")
      click_button("Logout")
      expect(page).to have_content("Sign in")
    end
  end

  describe "Acesso inválido" do
    it "redireciona usuário não autenticado" do
      logout_user(user)

      visit todos_path

      expect(page).to have_content("Sign in")
    end

    it "redireciona ao tentar acessar tarefa de outro usuário" do
      visit todo_path(999)

      expect(page).to have_current_path(todos_path)
      expect(page).to have_content("Tarefa não encontrada ou você não tem permissão.")
    end
    it "Não permite acessar tarefa de outro usuário" do
      other_user = create(:user)
      todo = create(:todo, user: other_user)

      visit todo_path(todo)

      expect(page).to have_current_path(todos_path)
      expect(page).to have_content("Tarefa não encontrada ou você não tem permissão.")
    end
  end
end
