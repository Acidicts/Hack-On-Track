class AddReferralIdToUser < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :referral_id, :string

    execute <<~SQL.squish
      UPDATE users
      SET referral_id = substr(md5(id::text || random()::text), 1, 16)
      WHERE referral_id IS NULL OR referral_id = ''
    SQL

    change_column_null :users, :referral_id, false
    add_index :users, :referral_id, unique: true
  end

  def down
    remove_index :users, :referral_id, if_exists: true
    remove_column :users, :referral_id
  end
end
