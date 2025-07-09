# spec/factories/users.rb
FactoryBot.define do
    factory :user do
      # Using Faker to generate realistic-looking data
      name { Faker::Name.name }
      sequence(:email) { |n| "test#{n}@example.com" } # Ensures unique emails for each user
      phone { Faker::PhoneNumber.phone_number }
    end
  end