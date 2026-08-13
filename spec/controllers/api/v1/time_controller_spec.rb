require 'rails_helper'

RSpec.describe Api::V1::TimeController, type: :controller do
  describe "GET #show" do
    let(:valid_timezone) { "Asia/Chita" }
    let(:invalid_timezone) { "Mars/Nowhere" }

    context "с корректным часовым поясом" do
      it "возвращает текущее время в формате ISO 8601" do
        get :show, params: { timezone: valid_timezone }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["timezone"]).to eq(valid_timezone)
        expect(json["current_time"]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[\+\-]\d{2}:\d{2}/)
      end

      it "создаёт запись в истории" do
        expect {
          get :show, params: { timezone: valid_timezone }
        }.to change(ApiRequest, :count).by(1)

        record = ApiRequest.last
        expect(record.timezone).to eq(valid_timezone)
        expect(record.client_ip).to be_present
        expect(record.requested_at).to be_present
      end
    end

    context "с некорректным часовым поясом" do
      it "возвращает 422 с сообщением об ошибке" do
        get :show, params: { timezone: invalid_timezone }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["error"]).to include("Invalid timezone")
      end

      it "всё равно сохраняет запрос в историю" do
        expect {
          get :show, params: { timezone: invalid_timezone }
        }.to change(ApiRequest, :count).by(1)
      end
    end

    context "без параметра timezone" do
      it "возвращает 422 с сообщением об ошибке" do
        get :show

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["error"]).to include("required")
      end
    end

    context "когда происходит непредвиденная ошибка" do
      before do
        allow(Time).to receive(:current).and_raise(StandardError.new("Something went wrong"))
      end

      it "возвращает 500 с общим сообщением" do
        get :show, params: { timezone: valid_timezone }

        expect(response).to have_http_status(:internal_server_error)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Internal server error")
      end
    end
  end
end