class AddSoundcloudFieldsToSessions < ActiveRecord::Migration[7.0]
  def change
    add_column :sessions, :soundcloud_id, :bigint
    add_column :sessions, :soundcloud_url, :string
    add_column :sessions, :published_at, :datetime

    add_index :sessions, :soundcloud_id, unique: true
    add_index :sessions, :soundcloud_url, unique: true
    add_index :sessions, :published_at

    # The player is now built from soundcloud_url instead of pasted HTML.
    remove_column :sessions, :soundcloud_embed_code, :text
  end
end
