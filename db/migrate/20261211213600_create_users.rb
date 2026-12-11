class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :hack_club_id, null: false
      t.string :email
      t.string :name
      t.string :first_name
      t.string :last_name
      t.string :slack_id
      t.string :verification_status
      t.string :access_token
      t.string :refresh_token
      t.datetime :token_expires_at

      t.timestamps
    end

    add_index :users, :hack_club_id, unique: true
    add_index :users, :email
  end
end
