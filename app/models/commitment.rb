class Commitment < ApplicationRecord
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :start_time, presence: true
  validates :end_time, presence: true
  validate :end_time_after_start_time
  validate :no_time_conflicts, on: [:create, :update]

  scope :in_time_range, ->(start_time, end_time) {
    where(
      "(start_time < ? AND end_time > ?) OR (start_time < ? AND end_time > ?) OR (start_time >= ? AND end_time <= ?)",
      end_time, start_time, end_time, start_time, start_time, end_time
    )
  }

  scope :ordered_by_start_time, -> { order(:start_time) }

  def duration
    return 0 if start_time.nil? || end_time.nil?
    (end_time - start_time) / 1.hour
  end

  def duration_formatted
    hours = duration.floor
    minutes = ((duration - hours) * 60).round
    if hours > 0
      "#{hours}h #{minutes}min"
    else
      "#{minutes}min"
    end
  end

  def conflicts_with?(other_commitment)
    return false if other_commitment.nil? || (persisted? && other_commitment.persisted? && other_commitment.id == id)
    
    start_time < other_commitment.end_time && end_time > other_commitment.start_time
  end

  private

  def end_time_after_start_time
    return unless start_time && end_time
    
    if end_time <= start_time
      errors.add(:end_time, "deve ser posterior à data de início")
    end
  end

  def no_time_conflicts
    return unless start_time && end_time

    conflicting_commitments = Commitment.in_time_range(start_time, end_time)
    conflicting_commitments = conflicting_commitments.where.not(id: id) if persisted?

    if conflicting_commitments.exists?
      conflicting_commitment = conflicting_commitments.first
      errors.add(:base, "Conflito de horário detectado com o compromisso '#{conflicting_commitment.name}' (#{conflicting_commitment.start_time.strftime('%d/%m/%Y às %H:%M')} - #{conflicting_commitment.end_time.strftime('%H:%M')})")
    end
  end
end
