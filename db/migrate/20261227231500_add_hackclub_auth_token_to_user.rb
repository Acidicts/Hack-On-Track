class AddHackclubAuthTokenToUser < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :hackclub_auth_token, :string
  end
end
