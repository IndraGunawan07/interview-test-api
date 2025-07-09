# spec/factories/users.rb
FactoryBot.define do
    factory :job do
      # Using Faker to generate realistic-looking data
      title { Faker::Job.title }
      description { Faker::Lorem.paragraph }
      status { "completed" }
      association :user
    end
  end