module Api
  module V1
    class BaseController < ApplicationController
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity

      rescue_from ActionController::ParameterMissing do |exception|
        render json: {
          status: 'error',
          code: 422,
          message: exception.message,
          details: "Missing required parameter: #{exception.param}"
        }, status: :unprocessable_content # Or :unprocessable_entity, both map to 422
      end

      private

      def not_found
        render json: { error: 'Record not found' }, status: :not_found
      end

      def unprocessable_entity(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
