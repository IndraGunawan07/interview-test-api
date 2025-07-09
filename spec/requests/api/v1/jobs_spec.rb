require 'rails_helper' # Loads Rails-specific test helpers and RSpec setup

RSpec.describe 'Api::V1::Jobs', type: :request do
    # This line ensures that all data created by FactoryBot is cleaned up
    # before and after each test example, ensuring test isolation.
    include FactoryBot::Syntax::Methods

    # GET /api/v1/jobs (INDEX JOBS) TEST
    describe 'GET /api/v1/jobs' do
        let!(:user) { create(:user) }
        let!(:jobs) { create_list(:job, 3, user: user) }

        it 'returns a list of jobs with a 200 OK status' do
            get api_v1_jobs_path

            expect(response).to have_http_status(:ok)

            json_response = JSON.parse(response.body)

            expect(json_response.count).to eq(3)

            expect(json_response.first['title']).to eq(jobs.first.title)
            expect(json_response.first['description']).to eq(jobs.first.description)
            expect(json_response.first['status']).to eq(jobs.first.status)
            expect(json_response.first['user_id']).to eq(user.id)
        end

        it 'returns an empty array if no jobs exist' do
            User.destroy_all
      
            get api_v1_jobs_path
      
            expect(response).to have_http_status(:ok)
            json_response = JSON.parse(response.body)
            expect(json_response).to be_empty
          end
    end

    # POST /api/v1/jobs (CREATE JOBS) TEST
    describe 'POST /api/v1/jobs' do
        let!(:user) { create(:user) }
        context 'With Valid Parameter' do
            it 'Creates new jobs and return 201 created' do

                expect {
                    post api_v1_jobs_path, params: { job: { title: 'New Job Title', description: 'New Job Description', status: 'completed', user_id: user.id}}, as: :json
                }.to change(Job, :count).by(1)

                expect(response).to have_http_status(:created)

                json_response = JSON.parse(response.body)

                expect(json_response['title']).to eq('New Job Title')
                expect(json_response['description']).to eq('New Job Description')
                expect(json_response['status']).to eq('completed')
                expect(json_response['user_id']).to eq(user.id)
            end
        end

        context 'with invalid parameters' do
            it 'does not create a new Job with missing required fields' do
                post api_v1_jobs_path, params: { job: { description: 'Title and Status blank', user_id: user.id} }, as: :json

                expect(response).to have_http_status(:unprocessable_content)

                json_response = JSON.parse(response.body)

                expect(json_response).to have_key('errors')

                expect(json_response['errors']).to include("Title can't be blank")
                expect(json_response['errors']).to include("Status can't be blank")
            end

            it 'does not create a new Job with an invalid (non-existent) user_id' do
                post api_v1_jobs_path, params: { job: { title: 'New Job Title', description: 'New Job Description', status: 'completed', user_id: 99999}}, as: :json

                expect(response).to have_http_status(:unprocessable_content)

                json_response = JSON.parse(response.body)
                expect(json_response).to have_key('errors')

                expect(json_response['errors']).to include("User must exist")
            end

            it 'returns 422 Unprocessable Content if the top-level :job param is missing' do
                post api_v1_jobs_path, params: {}, as: :json

                expect(response).to have_http_status(:unprocessable_content)

                json_response = JSON.parse(response.body)
                
                expect(json_response['details']).to eq("Missing required parameter: job")
            end
        end
    end

    # PUT /api/v1/job/:id (UPDATE JOBS) TEST
    describe 'PUT /api/v1/job/:id' do
        let!(:job) { create(:job) }
        let!(:new_user) { create(:user) }

        context 'when update success' do
            it 'updates the job with valid parameters and returns 200 OK' do
                put api_v1_job_path(job.id), params: { job: { title: 'Updated Job Title', description: 'Updated Job Description', status: 'pending', user_id: new_user.id } }, as: :json

                expect(response).to have_http_status(:ok)

                json_response = JSON.parse(response.body)

                expect(json_response['id']).to eq(job.id)
                expect(json_response['title']).to eq('Updated Job Title')
                expect(json_response['description']).to eq('Updated Job Description')
                expect(json_response['status']).to eq('pending')
                expect(json_response['user_id']).to eq(new_user.id)
            end
        end

        context 'when update fail' do
        it 'returns 404 Not Found if the job does not exist' do 
            put api_v1_job_path(99999), params: { job: { title: 'Updated Job Title', description: 'Updated Job Description', status: 'pending', user_id: new_user.id } }, as: :json

            expect(response).to have_http_status(:not_found)

            json_response = JSON.parse(response.body)

            expect(json_response['error']).to eq('Record not found')
        end

        it 'returns 422 Unprocessable Content if the top-level :job param is missing' do
            put api_v1_job_path(job.id), params: {}, as: :json

            expect(response).to have_http_status(:unprocessable_content)

            json_response = JSON.parse(response.body)
            
            expect(json_response['details']).to eq("Missing required parameter: job")
        end
        end
    end

    # GET 'api/v1/job/:id' (DETAIL JOB) TEST
    describe 'GET /api/v1/job/:id' do
        let!(:job) { create(:job) }
    
        context 'when the job exist' do 
          it 'returns the job details with a 200 OK status' do
            get api_v1_job_path(job.id)
      
            expect(response).to have_http_status(:ok)
      
            json_response = JSON.parse(response.body)
      
            expect(json_response['id']).to eq(job.id)
            expect(json_response['title']).to eq(job.title)
            expect(json_response['description']).to eq(job.description)
            expect(json_response['status']).to eq(job.status)
            expect(json_response['user_id']).to eq(job.user_id)
          end
        end
    
        context 'when the job does not exist' do
          it 'return 404 record not found' do
            get api_v1_job_path(999999)
    
            expect(response).to have_http_status(:not_found)
    
            json_response = JSON.parse(response.body)
    
            expect(json_response['error']).to eq('Record not found')
          end
        end
    end

    # DELETE /api/v1/job/v1 (DELETE job) TEST
    describe 'DELETE /api/v1/job/:id' do
        let!(:job) { create(:job) }
        context 'Delete Success' do
        it 'deletes the job and returns 204 No Content' do
            expect {
                delete api_v1_job_path(job.id)
            }.to change(Job, :count).by(-1)

            expect(response).to have_http_status(:no_content)
            expect(response.body).to be_empty
        end
        end

        context 'Delete Fail' do
        it 'returns 404 Not Found if the job does not exist' do 
            delete api_v1_job_path(99999)

            expect(response).to have_http_status(:not_found)

            json_response = JSON.parse(response.body)

            expect(json_response['error']).to eq('Record not found')
        end
        end
    end
end