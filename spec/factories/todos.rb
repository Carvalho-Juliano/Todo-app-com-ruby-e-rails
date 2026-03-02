FactoryBot.define do
  factory :todo do
    title { "testando a criação de tarefas" }
    comment { "teste teste teste" }
    date { Faker::Date.forward(days: 23) }
    status { false }
    association :user
  end
end
