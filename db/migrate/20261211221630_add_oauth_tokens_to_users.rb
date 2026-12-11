class AddOauthTokensToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :access_token, :string unless column_exists?(:users, :access_token)
    add_column :users, :refresh_token, :string unless column_exists?(:users, :refresh_token)
    add_column :users, :token_expires_at, :datetime unless column_exists?(:users, :token_expires_at)
  end
end
