class AddRepostedToSessions < ActiveRecord::Migration[7.0]
  def change
    # true for tracks by other artists that GrooveCore reposted on SoundCloud.
    add_column :sessions, :reposted, :boolean, default: false, null: false
  end
end
