# Chats with Soilmate (the AI assistant). A chat can be about one planting
# ("Ask about my basil") or general (planting_id empty).
class AddSoilmateChats < ActiveRecord::Migration[8.1]
  def change
    create_table :chats do |t|
      t.references :user, null: false, foreign_key: true
      t.references :planting, foreign_key: true
      t.string :title, null: false
      t.timestamps
    end

    create_table :messages do |t|
      t.references :chat, null: false, foreign_key: true
      t.string :role, null: false
      t.text :content, null: false
      t.timestamps
    end
  end
end
