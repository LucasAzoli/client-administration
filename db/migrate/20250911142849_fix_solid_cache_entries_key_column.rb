class FixSolidCacheEntriesKeyColumn < ActiveRecord::Migration[8.0]
  def change
    change_column :solid_cache_entries, :key, :text, null: false
  end
end
