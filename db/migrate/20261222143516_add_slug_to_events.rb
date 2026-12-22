class AddSlugToEvents < ActiveRecord::Migration[7.0]
  class MigrationEvent < ActiveRecord::Base
    self.table_name = "events"
  end

  def up
    add_column :events, :slug, :string

    taken = []
    MigrationEvent.order(:created_at, :id).find_each do |event|
      base = event.title.to_s.parameterize.presence || "event"
      slug = base
      slug = "#{base}-#{taken.count { |s| s.start_with?(base) } + 1}" while taken.include?(slug)
      taken << slug
      event.update_columns(slug: slug)
    end

    change_column_null :events, :slug, false
    add_index :events, :slug, unique: true
  end

  def down
    remove_index :events, :slug
    remove_column :events, :slug
  end
end
