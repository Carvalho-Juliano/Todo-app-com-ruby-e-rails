require 'rails_helper'

RSpec.describe Todo, type: :model do
  describe "Testando a model Todo" do
    context "Testando validações" do
      it "dados válidos" do
        todo = build(:todo)
        expect(todo).to be_valid
      end

      it "permite ATUALIZAR para uma data passada" do
        todo = create(:todo, date: Date.tomorrow)
        todo.date = 2.days.ago

        expect(todo).to be_valid
      end
    end

    context "dados inválidos" do
      it "Tarefa sem título" do
        todo = build(:todo, title: nil)
        expect(todo).not_to be_valid
        expect(todo.errors[:title]).to include("can't be blank")
      end
      it "Tarefa sem data" do
        todo = build(:todo, date: nil)
        expect(todo).not_to be_valid
        expect(todo.errors[:date]).to include("can't be blank")
      end
      it "Não permite tarefa com data no passado" do
        todo = build(:todo, date: 2.days.ago)
        expect(todo).not_to be_valid
        expect(todo.errors[:date]).to include("Tarefa nao pode ser criada no passado")
      end
    end
  end

  context "Testando associações" do
    before do
      @user = create(:user)
    end
    it "A tarefa deve pertencer a um usuário" do
      todo1 = create(:todo, user: @user)
      todo2 = create(:todo, user: @user)

      expect(@user.todos).to include(todo1, todo2)
    end

    it "Deleta as tarefas associadas ao usuário caso o usuário seja removido" do
      create(:todo, user: @user)

      expect { @user.destroy }.to change(Todo, :count).by(-1)
    end
  end

  describe "Testando escopos" do
    context "#overdue" do
      it "retorna apenas tarefas atrasadas e nao concluídas" do
        overdue = create(:todo, status: false)
        overdue.update_column(:date, 2.days.ago)
        future = create(:todo, date: 2.days.from_now, status: false)
        completed = create(:todo, status: true)

        result = Todo.overdue

        expect(result).to include(overdue)
        expect(result).not_to include(future)
        expect(result).not_to include(completed)
      end
    end

    context "#today" do
      it "retorna true se a tarefa foi criada no dia" do
        today_todo = create(:todo, date: Date.today)
        result = Todo.today
        expect(result).to include(today_todo)
      end
      it "retorna tarefas que nao estão de acordo com a data do dia atual" do
        todo = create(:todo)
        result = Todo.today
        expect(result).not_to include(todo)
      end
    end

    context "#uncompleted" do
      it "retorna as tarefas incompletas" do
        todo = create(:todo, status: false)
        result = Todo.uncompleted
        expect(result).to include(todo)
      end
    end
  end
end
