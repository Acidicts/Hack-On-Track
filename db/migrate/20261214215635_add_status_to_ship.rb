class AddStatusToShip < ActiveRecord::Migration[8.1]
  def change
    add_column :ships, :status, :integer, default: 0, null: false
  end
end
