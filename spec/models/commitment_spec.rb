require 'rails_helper'

RSpec.describe Commitment, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      commitment = build(:commitment)
      expect(commitment).to be_valid
    end

    it 'requires a name' do
      commitment = build(:commitment, name: nil)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:name]).to include("can't be blank")
    end

    it 'requires name to be at least 2 characters' do
      commitment = build(:commitment, name: 'A')
      expect(commitment).not_to be_valid
      expect(commitment.errors[:name]).to include("is too short (minimum is 2 characters)")
    end

    it 'requires name to be at most 100 characters' do
      commitment = build(:commitment, name: 'A' * 101)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:name]).to include("is too long (maximum is 100 characters)")
    end

    it 'requires a start_time' do
      commitment = build(:commitment, start_time: nil)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:start_time]).to include("can't be blank")
    end

    it 'requires an end_time' do
      commitment = build(:commitment, end_time: nil)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:end_time]).to include("can't be blank")
    end

    it 'requires end_time to be after start_time' do
      start_time = Time.current + 1.hour
      commitment = build(:commitment, start_time: start_time, end_time: start_time - 1.hour)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:end_time]).to include("deve ser posterior à data de início")
    end

    it 'does not allow end_time to be equal to start_time' do
      start_time = Time.current + 1.hour
      commitment = build(:commitment, start_time: start_time, end_time: start_time)
      expect(commitment).not_to be_valid
      expect(commitment.errors[:end_time]).to include("deve ser posterior à data de início")
    end
  end

  describe 'time conflict validation' do
    let(:base_time) { Time.current + 2.hours }
    let!(:existing_commitment) { create(:commitment, start_time: base_time, end_time: base_time + 1.hour) }

    it 'prevents overlapping commitments' do
      overlapping_commitment = build(:commitment, 
        start_time: base_time + 30.minutes, 
        end_time: base_time + 1.5.hours
      )
      expect(overlapping_commitment).not_to be_valid
      expect(overlapping_commitment.errors[:base]).to include(/Conflito de horário detectado/)
    end

    it 'prevents commitments that start during another commitment' do
      overlapping_commitment = build(:commitment,
        start_time: base_time + 30.minutes,
        end_time: base_time + 45.minutes
      )
      expect(overlapping_commitment).not_to be_valid
      expect(overlapping_commitment.errors[:base]).to include(/Conflito de horário detectado/)
    end

    it 'prevents commitments that end during another commitment' do
      overlapping_commitment = build(:commitment,
        start_time: base_time - 30.minutes,
        end_time: base_time + 30.minutes
      )
      expect(overlapping_commitment).not_to be_valid
      expect(overlapping_commitment.errors[:base]).to include(/Conflito de horário detectado/)
    end

    it 'allows non-overlapping commitments' do
      non_overlapping_commitment = build(:commitment,
        start_time: base_time + 2.hours,
        end_time: base_time + 3.hours
      )
      expect(non_overlapping_commitment).to be_valid
    end

    it 'allows updating the same commitment' do
      existing_commitment.name = "Updated Name"
      expect(existing_commitment).to be_valid
    end
  end

  describe 'scopes' do
    let!(:past_commitment) { create(:commitment, :past) }
    let!(:today_commitment) { create(:commitment, :today) }
    let!(:tomorrow_commitment) { create(:commitment, :tomorrow) }

    describe '.ordered_by_start_time' do
      it 'orders commitments by start_time' do
        commitments = Commitment.ordered_by_start_time
        expect(commitments.first).to eq(past_commitment)
        expect(commitments.last).to eq(tomorrow_commitment)
      end
    end

    describe '.in_time_range' do
      it 'finds commitments in the specified time range' do
        start_range = Date.current.beginning_of_day
        end_range = Date.current.end_of_day
        
        commitments = Commitment.in_time_range(start_range, end_range)
        expect(commitments).to include(today_commitment)
        expect(commitments).not_to include(past_commitment)
        expect(commitments).not_to include(tomorrow_commitment)
      end
    end
  end

  describe 'instance methods' do
    let(:commitment) { build(:commitment, start_time: Time.current + 1.hour, end_time: Time.current + 3.hours) }

    describe '#duration' do
      it 'calculates duration in hours' do
        expect(commitment.duration).to be_within(0.01).of(2.0)
      end
    end

    describe '#duration_formatted' do
      it 'formats duration as hours and minutes' do
        expect(commitment.duration_formatted).to eq("2h 0min")
      end

      it 'formats duration as minutes only for short durations' do
        short_commitment = build(:commitment, start_time: Time.current + 1.hour, end_time: Time.current + 1.5.hours)
        expect(short_commitment.duration_formatted).to eq("30min")
      end
    end

    describe '#conflicts_with?' do
      let(:base_time) { Time.current + 1.hour }
      let(:commitment) { build(:commitment, start_time: base_time, end_time: base_time + 2.hours) }
      let(:other_commitment) { build(:commitment, start_time: base_time + 30.minutes, end_time: base_time + 1.5.hours) }

      it 'returns true for conflicting commitments' do
        expect(commitment.conflicts_with?(other_commitment)).to be true
      end

      it 'returns false for non-conflicting commitments' do
        non_conflicting = build(:commitment, start_time: base_time + 4.hours, end_time: base_time + 5.hours)
        expect(commitment.conflicts_with?(non_conflicting)).to be false
      end

      it 'returns false when comparing with itself' do
        commitment.save!
        expect(commitment.conflicts_with?(commitment)).to be false
      end
    end
  end
end
