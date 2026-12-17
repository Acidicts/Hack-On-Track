class AllowNullOnDevlogsShipId < ActiveRecord::Migration[8.1]
  def up
    change_column_null :devlogs, :ship_id, true
  end

  def down
    change_column_null :devlogs, :ship_id, false
  end
end
