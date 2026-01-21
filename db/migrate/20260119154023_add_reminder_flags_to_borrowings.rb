class AddReminderFlagsToBorrowings < ActiveRecord::Migration[8.1]
  def change
    add_column :borrowings, :reminder_3_days_sent, :boolean, default: false
    add_column :borrowings, :reminder_today_sent, :boolean, default: false
  end
end
