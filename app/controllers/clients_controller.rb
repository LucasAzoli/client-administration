class ClientsController < ApplicationController
  before_action :set_client, only: [:show, :edit, :update, :destroy]

  def index
    @clients = Client.all
  end

  def show
  end

  def new
    @client = Client.new
  end

  def edit
  end

  def create
    @client = Client.new(client_params)

    if @client.save
      ActionCable.server.broadcast(
        "clients_dashboard",
        { html: ApplicationController.render(partial: "clients/client", locals: { client: @client }) }
      )
      redirect_to @client, notice: 'Cliente foi criado com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @client.update(client_params)
      redirect_to @client, notice: 'Cliente foi atualizado com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @client.destroy
    redirect_to clients_url, notice: 'Cliente foi removido com sucesso.'
  end

  def upload_csv
  end

  def import_csv
    if params[:csv_file].blank?
      redirect_to upload_csv_clients_path, alert: 'Por favor, selecione um arquivo CSV.'
      return
    end

    csv_file = params[:csv_file]
    
    unless csv_file.content_type == 'text/csv' || csv_file.original_filename.end_with?('.csv')
      redirect_to upload_csv_clients_path, alert: 'Por favor, selecione um arquivo CSV válido.'
      return
    end

    temp_file = Tempfile.new(['csv_import', '.csv'])
    temp_file.write(csv_file.read.force_encoding('UTF-8'))
    temp_file.close
    
    CsvImportJob.perform_later(temp_file.path)

    redirect_to clients_path, notice: 'CSV import iniciado. Os clientes serão importados em segundo plano.'
  end

  private

  def set_client
    @client = Client.find(params[:id])
  end

  def client_params
    params.require(:client).permit(:name, :address, :city, :state, :cep, :phone, :cpf)
  end
end
