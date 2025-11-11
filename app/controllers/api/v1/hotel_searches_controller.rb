module Api
  module V1
    class HotelSearchesController < ApplicationController
      # GET /api/v1/hotel_searches/cities
      def cities
        service = BoomnowApiService.new
        result = service.get_cities

        if result[:status] == :ok
          render json: result[:data], status: :ok
        else
          render json: { error: result[:error] }, status: result[:status]
        end
      end

      # GET /api/v1/hotel_searches
      def index
        validate_params!

        service = BoomnowApiService.new
        result = service.search_hotels(
          location: search_params[:location],
          adults: search_params[:adults] || 2,
          check_in: search_params[:check_in],
          check_out: search_params[:check_out]
        )

        if result[:status] == :ok
          render json: result[:data], status: :ok
        else
          render json: { error: result[:error] }, status: result[:status]
        end
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      private

      def search_params
        params.permit(:location, :adults, :check_in, :check_out)
      end

      def validate_params!
        params.require(:location)

        if params[:adults].present?
          adults = params[:adults].to_i
          if adults < 1 || adults > 20
            raise ActionController::ParameterMissing, "adults must be between 1 and 20"
          end
        end
      end
    end
  end
end
