# Chats and messages will be recreated by the ruby_llm generator.
class DropChatsAndMessages < ActiveRecord::Migration[8.1]
  def change
    drop_table :messages do |t|
      t.references :chat, null: false, foreign_key: true
      t.string :role
      t.string :content
      t.timestamps
    end

    drop_table :chats do |t|
      t.references :user, null: false, foreign_key: true
      t.references :planting, foreign_key: true
      t.string :title
      t.timestamps
    end
  end
end
