class CreateTodos < ActiveRecord::Migration[8.1]
  def change
    create_table :todos do |t|
      t.string :title
      t.text :comment
      t.boolean :status
      t.date :date

      t.timestamps
    end
  end
end
