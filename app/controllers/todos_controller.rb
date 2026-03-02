class TodosController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  before_action :set_todo, only: %i[ edit show destroy update ]
  def index
    scope =
    case params[:filter]
    when "today" then Current.user.todos.today
    when "uncompleted" then Current.user.todos.uncompleted
    when "overdue" then Current.user.todos.overdue
    else Current.user.todos.where(status: false)
    end

    @overdue_todo = Current.user.todos.overdue
    @overdue_todos_count = Current.user.todos.overdue.count
    @pagy, @todos = pagy(:offset, scope)

    @completed_todos = Current.user.todos.where(status: true)
  end

  def show
  end

  def new
    @todo = Todo.new
  end

  def edit
  end

  def create
    @todo = Current.user.todos.new(todo_params)

    respond_to do |format|
      if @todo.save
        format.html { redirect_to @todo, notice: "Tarefa criada com sucesso." }
        format.json { render :show, status: :created, location: @user }
      else
        format.html do
          flash.now[:alert] = "Preencha todos os campos ao tentar cadastrar uma tarefa"
          render :new, status: :unprocessable_entity
        end
      end
    end
  end

  def update
    respond_to do |format|
      if @todo.update(todo_params)
        format.html { redirect_to todo_path(@todo), notice: "Tarefa atualizada com sucesso!" }
        format.json { render :show, status: :ok, location: @todo }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @todo.destroy!

    respond_to do |format|
      format.turbo_stream { redirect_to todos_path, notice: "Tarefa removida com sucesso!", status: :see_other }
      format.html { redirect_to todos_path, notice: "Tarefa removida com sucesso!", status: :see_other }
    end
  end

  private
    def set_todo
      @todo = Current.user.todos.find(params.expect(:id))
    end

    def todo_params
      params.expect(todo: [ :title, :comment, :date, :status ])
    end

    def record_not_found
      redirect_to todos_path, alert: " - Tarefa não encontrada ou você não tem permissão."
    end
end
