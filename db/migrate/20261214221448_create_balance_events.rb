class CreateBalanceEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :balance_events do |t|
      t.integer :change, default: 0, null: false
      t.text :action
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
