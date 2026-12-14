class AddShipToDevlog < ActiveRecord::Migration[8.1]
  def change
    add_reference :devlogs, :ship, null: true, foreign_key: true
  end
end
