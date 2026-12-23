class AddOwnerSlugToSessions < ActiveRecord::Migration[7.0]
  def change
    # nil: shown on GrooveCore's Sessions pages. A founder's slug ("tomas"): a
    # track from their own SoundCloud profile, shown on their page only.
    add_column :sessions, :owner_slug, :string
    add_index :sessions, :owner_slug
  end
end
