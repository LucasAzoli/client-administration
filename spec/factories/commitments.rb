FactoryBot.define do
  factory :commitment do
    name { Faker::Lorem.words(number: 2).join(' ').titleize }
    sequence(:start_time) { |n| n.days.from_now + 1.hour }
    sequence(:end_time) { |n| n.days.from_now + 2.hours }

    trait :today do
      start_time { Faker::Time.between(from: Date.current.beginning_of_day, to: Date.current.end_of_day) }
      end_time { start_time + 1.hour }
    end

    trait :tomorrow do
      start_time { Faker::Time.between(from: 1.day.from_now.beginning_of_day, to: 1.day.from_now.end_of_day) }
      end_time { start_time + 1.hour }
    end

    trait :past do
      start_time { Faker::Time.between(from: 30.days.ago, to: 1.day.ago) }
      end_time { start_time + 1.hour }
    end

    trait :conflicting do
      start_time { Time.current + 2.hours }
      end_time { start_time + 1.hour }
    end
  end
end
