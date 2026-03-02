class Todo < ApplicationRecord
  scope :today, -> { where(date: Date.today) }
  scope :overdue, -> { where("date < ? AND status = false", Date.today) }
  scope :uncompleted, -> { where(status: false) }
  validates :title, presence: true, length: { maximum: 50 }
  validate :date_cannot_be_in_the_past, on: :create
  validates :date, presence: true

  belongs_to :user

  def date_cannot_be_in_the_past
    if date.present? && date < Date.today
      errors.add(:date, "Tarefa nao pode ser criada no passado")
    end
  end
end
