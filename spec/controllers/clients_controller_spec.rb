require 'rails_helper'

RSpec.describe ClientsController, type: :controller do
  render_views
  before { sign_in }
  let(:valid_attributes) do
    {
      name: 'João Silva',
      address: 'Rua das Flores, 123',
      city: 'São Paulo',
      state: 'SP',
      cep: '01234567',
      phone: '11987654321',
      cpf: '12345678901'
    }
  end

  let(:invalid_attributes) do
    {
      name: '',
      address: '',
      city: '',
      state: '',
      cep: '',
      phone: '',
      cpf: ''
    }
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'displays all clients' do
      client = create(:client)
      get :index
      expect(response.body).to include(ERB::Util.html_escape(client.name))
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      client = create(:client)
      get :show, params: { id: client.to_param }
      expect(response).to be_successful
    end

    it 'displays the requested client' do
      client = create(:client)
      get :show, params: { id: client.to_param }
      expect(response.body).to include(ERB::Util.html_escape(client.name))
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end

    it 'displays the new client form' do
      get :new
      expect(response.body).to include('Novo Cliente')
    end
  end

  describe 'GET #edit' do
    it 'returns a successful response' do
      client = create(:client)
      get :edit, params: { id: client.to_param }
      expect(response).to be_successful
    end

    it 'displays the edit client form' do
      client = create(:client)
      get :edit, params: { id: client.to_param }
      expect(response.body).to include('Editar Cliente')
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new Client' do
        expect {
          post :create, params: { client: valid_attributes }
        }.to change(Client, :count).by(1)
      end

      it 'creates a persisted client' do
        post :create, params: { client: valid_attributes }
        expect(Client.last).to be_persisted
        expect(Client.last.name).to eq(valid_attributes[:name])
      end

      it 'redirects to the created client' do
        post :create, params: { client: valid_attributes }
        expect(response).to redirect_to(Client.last)
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new Client' do
        expect {
          post :create, params: { client: invalid_attributes }
        }.not_to change(Client, :count)
      end

      it 'does not create a persisted client' do
        post :create, params: { client: invalid_attributes }
        expect(Client.count).to eq(0)
      end

      it 'returns unprocessable entity status' do
        post :create, params: { client: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with duplicate CPF' do
      before { create(:client, cpf: '12345678901') }

      it 'does not create a new Client' do
        expect {
          post :create, params: { client: valid_attributes }
        }.not_to change(Client, :count)
      end

      it 'returns unprocessable entity status' do
        post :create, params: { client: valid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'PUT #update' do
    let(:client) { create(:client) }

    context 'with valid parameters' do
      let(:new_attributes) do
        {
          name: 'Maria Santos',
          address: 'Avenida Paulista, 1000',
          city: 'São Paulo',
          state: 'SP',
          cep: '01310100',
          phone: '11999888777',
          cpf: client.cpf
        }
      end

      it 'updates the requested client' do
        put :update, params: { id: client.to_param, client: new_attributes }
        client.reload
        expect(client.name).to eq('Maria Santos')
        expect(client.address).to eq('Avenida Paulista, 1000')
      end

      it 'redirects to the client' do
        put :update, params: { id: client.to_param, client: new_attributes }
        expect(response).to redirect_to(client)
      end
    end

    context 'with invalid parameters' do
      it 'does not update the client' do
        original_name = client.name
        put :update, params: { id: client.to_param, client: invalid_attributes }
        client.reload
        expect(client.name).to eq(original_name)
      end

      it 'returns unprocessable entity status' do
        put :update, params: { id: client.to_param, client: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the requested client' do
      client = create(:client)
      expect {
        delete :destroy, params: { id: client.to_param }
      }.to change(Client, :count).by(-1)
    end

    it 'redirects to the clients list' do
      client = create(:client)
      delete :destroy, params: { id: client.to_param }
      expect(response).to redirect_to(clients_url)
    end
  end

  describe 'GET #upload_csv' do
    it 'returns a successful response' do
      get :upload_csv
      expect(response).to be_successful
    end

    it 'displays the CSV upload form' do
      get :upload_csv
      expect(response.body).to include('Upload CSV')
    end
  end

  describe 'POST #import_csv' do
    let(:csv_content) do
      <<~CSV
        name,address,city,state,cep,phone,cpf
        João Silva,Rua das Flores 123,São Paulo,SP,01234567,11987654321,12345678901
      CSV
    end

    let(:csv_file) do
      file = Tempfile.new([ 'test', '.csv' ])
      file.write(csv_content)
      file.rewind
      file
    end

    after do
      csv_file.close
      csv_file.unlink
    end

    context 'with valid CSV file' do
      it 'enqueues the CSV import job' do
        expect {
          post :import_csv, params: { csv_file: fixture_file_upload(csv_file.path, 'text/csv') }
        }.to have_enqueued_job(CsvImportJob)
      end

      it 'redirects with success message' do
        post :import_csv, params: { csv_file: fixture_file_upload(csv_file.path, 'text/csv') }
        expect(response).to redirect_to(clients_path)
        expect(flash[:notice]).to include('CSV import iniciado')
      end
    end

    context 'without CSV file' do
      it 'redirects with error message' do
        post :import_csv
        expect(response).to redirect_to(upload_csv_clients_path)
        expect(flash[:alert]).to include('Por favor, selecione um arquivo CSV')
      end
    end

    context 'with invalid file type' do
      let(:text_file) do
        file = Tempfile.new([ 'test', '.txt' ])
        file.write('This is not a CSV file')
        file.rewind
        file
      end

      after do
        text_file.close
        text_file.unlink
      end

      it 'redirects with error message' do
        post :import_csv, params: { csv_file: fixture_file_upload(text_file.path, 'text/plain') }
        expect(response).to redirect_to(upload_csv_clients_path)
        expect(flash[:alert]).to include('Por favor, selecione um arquivo CSV válido')
      end
    end
  end
end
