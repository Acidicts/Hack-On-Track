class AddHackatimeTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :hackatime_token, :string unless column_exists?(:users, :hackatime_token)
  end
end
