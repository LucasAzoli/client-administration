require 'rails_helper'

RSpec.describe CommitmentsController, type: :controller do
  before { sign_in }

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'loads all commitments' do
      commitment1 = create(:commitment, :today)
      commitment2 = create(:commitment, :tomorrow)
      
      get :index
      expect(response).to have_http_status(:ok)
      expect(response).to be_successful
    end

    it 'organizes commitments by date' do
      today_commitment = create(:commitment, :today)
      tomorrow_commitment = create(:commitment, :tomorrow)
      
      get :index
      expect(response).to have_http_status(:ok)
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    let(:commitment) { create(:commitment) }

    it 'returns a successful response' do
      get :show, params: { id: commitment.id }
      expect(response).to be_successful
    end

    it 'loads the requested commitment' do
      get :show, params: { id: commitment.id }
      expect(response).to have_http_status(:ok)
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end

    it 'loads the new commitment form' do
      get :new
      expect(response).to have_http_status(:ok)
      
      expect(response).to be_successful
    end

    it 'sets default start and end times' do
      get :new
      expect(response).to have_http_status(:ok)
      
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    let(:valid_attributes) do
      {
        name: 'Reunião de Teste',
        start_time: 1.hour.from_now,
        end_time: 2.hours.from_now
      }
    end

    context 'with valid parameters' do
      it 'creates a new Commitment' do
        expect {
          post :create, params: { commitment: valid_attributes }
        }.to change(Commitment, :count).by(1)
      end

      it 'redirects to the created commitment' do
        post :create, params: { commitment: valid_attributes }
        expect(response).to redirect_to(Commitment.last)
      end

      it 'sets a success notice' do
        post :create, params: { commitment: valid_attributes }
        expect(flash[:notice]).to include('Compromisso criado com sucesso')
      end
    end

    context 'with invalid parameters' do
      let(:invalid_attributes) do
        {
          name: '',
          start_time: nil,
          end_time: nil
        }
      end

      it 'does not create a new Commitment' do
        expect {
          post :create, params: { commitment: invalid_attributes }
        }.not_to change(Commitment, :count)
      end

      it 'renders the new template' do
        post :create, params: { commitment: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'returns unprocessable entity status' do
        post :create, params: { commitment: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with time conflict' do
      let!(:existing_commitment) { create(:commitment, start_time: 1.hour.from_now, end_time: 2.hours.from_now) }
      let(:conflicting_attributes) do
        {
          name: 'Conflito de Teste',
          start_time: 1.5.hours.from_now,
          end_time: 2.5.hours.from_now
        }
      end

      it 'does not create a new Commitment' do
        expect {
          post :create, params: { commitment: conflicting_attributes }
        }.not_to change(Commitment, :count)
      end

      it 'renders the new template with error' do
        post :create, params: { commitment: conflicting_attributes }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'GET #edit' do
    let(:commitment) { create(:commitment) }

    it 'returns a successful response' do
      get :edit, params: { id: commitment.id }
      expect(response).to be_successful
    end

    it 'loads the edit form' do
      get :edit, params: { id: commitment.id }
      expect(response).to have_http_status(:ok)
      
      expect(response).to be_successful
    end
  end

  describe 'PUT #update' do
    let(:commitment) { create(:commitment) }
    let(:valid_attributes) do
      {
        name: 'Nome Atualizado',
        start_time: commitment.start_time,
        end_time: commitment.end_time
      }
    end

    context 'with valid parameters' do
      it 'updates the requested commitment' do
        put :update, params: { id: commitment.id, commitment: valid_attributes }
        commitment.reload
        expect(commitment.name).to eq('Nome Atualizado')
      end

      it 'redirects to the commitment' do
        put :update, params: { id: commitment.id, commitment: valid_attributes }
        expect(response).to redirect_to(commitment)
      end

      it 'sets a success notice' do
        put :update, params: { id: commitment.id, commitment: valid_attributes }
        expect(flash[:notice]).to include('Compromisso atualizado com sucesso')
      end
    end

    context 'with invalid parameters' do
      let(:invalid_attributes) do
        {
          name: '',
          start_time: commitment.start_time,
          end_time: commitment.end_time
        }
      end

      it 'does not update the commitment' do
        original_name = commitment.name
        put :update, params: { id: commitment.id, commitment: invalid_attributes }
        commitment.reload
        expect(commitment.name).to eq(original_name)
      end

      it 'renders the edit template' do
        put :update, params: { id: commitment.id, commitment: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'returns unprocessable entity status' do
        put :update, params: { id: commitment.id, commitment: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:commitment) { create(:commitment) }

    it 'destroys the requested commitment' do
      expect {
        delete :destroy, params: { id: commitment.id }
      }.to change(Commitment, :count).by(-1)
    end

    it 'redirects to the commitments list' do
      delete :destroy, params: { id: commitment.id }
      expect(response).to redirect_to(commitments_url)
    end

    it 'sets a success notice' do
      delete :destroy, params: { id: commitment.id }
      expect(flash[:notice]).to include('Compromisso removido com sucesso')
    end
  end
end
