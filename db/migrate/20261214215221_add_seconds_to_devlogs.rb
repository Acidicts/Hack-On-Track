class AddSecondsToDevlogs < ActiveRecord::Migration[8.1]
  def change
    add_column :devlogs, :seconds, :bigint, default: 0, null: false
  end
end
