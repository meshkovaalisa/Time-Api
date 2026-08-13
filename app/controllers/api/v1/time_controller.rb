module Api
  module V1
    class TimeController < ApplicationController
      rescue_from StandardError, with: :handle_internal_error

      def show
        timezone = params[:timezone]

        ApiRequest.create!(
          timezone: timezone,
          client_ip: request.remote_ip,
          requested_at: Time.current
        )

        if timezone.blank?
          render_error("Timezone parameter is required", :unprocessable_entity)
          return
        end

        unless valid_timezone?(timezone)
          render_error("Invalid timezone: '#{timezone}'", :unprocessable_entity)
          return
        end

        current_time = Time.current.in_time_zone(timezone).iso8601

        render json: {
          timezone: timezone,
          current_time: current_time
        }, status: :ok
      end

      private

      def valid_timezone?(tz)
        ActiveSupport::TimeZone[tz].present?
      end

      def render_error(message, status)
        render json: { error: message }, status: status
      end

      def handle_internal_error(exception)
        Rails.logger.error("Internal error: #{exception.message}")
        render_error("Internal server error", :internal_server_error)
      end
    end
  end
end