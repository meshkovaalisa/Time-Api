class ApiRequest < ApplicationRecord
  validates :client_ip, :requested_at, presence: true
end