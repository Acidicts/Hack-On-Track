class DropUnusedImagesAndOauthTokens < ActiveRecord::Migration[8.1]
  def change
    drop_table :images do |t|
      t.references :devlog, null: false, foreign_key: true
      t.timestamps
    end

    remove_column :users, :access_token, :string
    remove_column :users, :refresh_token, :string
  end
end
