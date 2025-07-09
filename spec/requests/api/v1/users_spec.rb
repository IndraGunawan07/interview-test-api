# spec/requests/api/v1/users_spec.rb

require 'rails_helper' # Loads Rails-specific test helpers and RSpec setup

RSpec.describe 'Api::V1::Users', type: :request do
  # This line ensures that all data created by FactoryBot is cleaned up
  # before and after each test example, ensuring test isolation.
  include FactoryBot::Syntax::Methods

  # GET /api/v1/users (Index Action) Tests
  describe 'GET /api/v1/users' do
    let!(:users) { create_list(:user, 3) }

    it 'returns a list of users with a 200 OK status' do
      get api_v1_users_path

      expect(response).to have_http_status(:ok)

      json_response = JSON.parse(response.body)

      expect(json_response.count).to eq(3)
      expect(json_response.first['email']).to eq(users.first.email)
    end

    it 'returns an empty array if no users exist' do
      User.destroy_all

      get api_v1_users_path

      expect(response).to have_http_status(:ok)

      expect(JSON.parse(response.body)).to be_empty
    end
  end

  # POST /api/v1/users (Create Action) Tests
  describe 'POST /api/v1/users' do
    context 'with valid parameters' do
      it 'creates a new User' do
        expect {
          post api_v1_users_path, params: { user: { name: 'New User', email: 'new.user@example.com', phone: '0987654321' } }
        }.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)

        json_response = JSON.parse(response.body)

        expect(json_response['name']).to eq('New User')
        expect(json_response['email']).to eq('new.user@example.com')
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new User' do
        expect {
          post api_v1_users_path, params: { user: { name: '', email: 'invalid-email', phone: 'short' } }
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)

        json_response = JSON.parse(response.body)

        expect(json_response).to have_key('errors') 

        expect(json_response['errors']).to include("Name can't be blank")
        expect(json_response['errors']).to include("Email is invalid")
      end

      it 'returns a 422 Bad Request if the no payload was sent' do
        post api_v1_users_path, params: {}, as: :json

        expect(response).to have_http_status(:unprocessable_content)

        json_response = JSON.parse(response.body)

        expect(json_response['details']).to eq("Missing required parameter: user")
      end
    end
  end

  # GET /api/v1/user/:id (Users Detail) Tests
  describe 'GET /api/v1/user/:id' do
    let!(:user) { create(:user) }

    context 'when the user exist' do 
      it 'returns the user details with a 200 OK status' do
        get api_v1_user_path(user.id)
  
        expect(response).to have_http_status(:ok)
  
        json_response = JSON.parse(response.body)
  
        expect(json_response['id']).to eq(user.id)
        expect(json_response['email']).to eq(user.email)
        expect(json_response['name']).to eq(user.name)
        expect(json_response['phone']).to eq(user.phone)
      end
    end

    context 'when the user does not exist' do
      it 'return 404 record not found' do
        get api_v1_user_path(999999)

        expect(response).to have_http_status(:not_found)

        expect(JSON.parse(response.body)['error']).to eq('Record not found')
      end
    end
  end

  # PUT /api/v1/user/:id (UPDATE USERS) TEST
  describe 'PUT /api/v1/user/:id' do
    let!(:user) { create(:user) }
    context 'when update success' do
      it 'updates the user with valid parameters and returns 200 OK' do
        put api_v1_user_path(user.id), params: { user: { name: 'John Doe', email: 'johndoe@gmail.com', phone: '123456789' } }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)

        expect(json_response['name']).to eq('John Doe')
        expect(json_response['email']).to eq('johndoe@gmail.com')
        expect(json_response['phone']).to eq('123456789')
      end
    end

    context 'when update fail' do
      it 'returns 404 Not Found if the user does not exist' do 
        put api_v1_user_path(99999), params: { user: { name: 'John Doe', email: 'johndoe@gmail.com', phone: '123456789' } }, as: :json

        expect(response).to have_http_status(:not_found)

        expect(JSON.parse(response.body)['error']).to eq('Record not found')
      end

      it 'returns 422 Unprocessable Content for invalid parameters' do
        other_user = create(:user )

        put api_v1_user_path(user.id), params: { user: { email: other_user.email}}, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        
        expect(JSON.parse(response.body)['errors']).to include('Email has already been taken')
      end

      it 'returns 422 Unprocessable Content if the top-level :user param is missing' do
        put api_v1_user_path(user.id), params: {}, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        
        expect(JSON.parse(response.body)['details']).to eq("Missing required parameter: user")
      end
    end
  end

  # DELETE /api/v1/user/v1 (DELETE USER) TEST
  describe 'DELETE /api/v1/user/:id' do
    let!(:user) { create(:user) }
    context 'Delete Success' do
      it 'deletes the job and returns 204 No Content' do
        delete api_v1_user_path(user.id)

        expect(response).to have_http_status(:no_content)
      end
    end

    context 'Delete Fail' do
      it 'returns 404 Not Found if the user does not exist' do 
        delete api_v1_user_path(99999)

        expect(response).to have_http_status(:not_found)

        expect(JSON.parse(response.body)['error']).to eq('Record not found')
      end
    end
  end
end