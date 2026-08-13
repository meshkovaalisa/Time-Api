class CreateApiRequests < ActiveRecord::Migration[7.2]
  def change
    create_table :api_requests do |t|
      t.string :timezone
      t.string :client_ip
      t.datetime :requested_at

      t.timestamps
    end
  end
end
