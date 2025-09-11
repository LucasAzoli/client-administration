class CommitmentsController < ApplicationController
  before_action :set_commitment, only: [ :show, :edit, :update, :destroy ]

  def index
    @commitments = Commitment.ordered_by_start_time
    @today_commitments = @commitments.select { |c| c.start_time.to_date == Date.current }
    @upcoming_commitments = @commitments.select { |c| c.start_time.to_date > Date.current }
  end

  def show
  end

  def new
    @commitment = Commitment.new
    @commitment.start_time = Time.current.beginning_of_hour + 1.hour
    @commitment.end_time = @commitment.start_time + 1.hour
  end

  def create
    @commitment = Commitment.new(commitment_params)

    if @commitment.save
      redirect_to @commitment, notice: "Compromisso criado com sucesso!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @commitment.update(commitment_params)
      redirect_to @commitment, notice: "Compromisso atualizado com sucesso!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @commitment.destroy
    redirect_to commitments_url, notice: "Compromisso removido com sucesso!"
  end

  private

  def set_commitment
    @commitment = Commitment.find(params[:id])
  end

  def commitment_params
    params.require(:commitment).permit(:name, :start_time, :end_time)
  end
end
