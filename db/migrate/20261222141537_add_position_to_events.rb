class AddPositionToEvents < ActiveRecord::Migration[7.0]
  def up
    add_column :events, :position, :integer
    add_index :events, :position

    # Keep the current order: number existing events by when they were added.
    execute <<~SQL
      UPDATE events
      SET position = numbered.row_number
      FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY created_at, id) AS row_number FROM events) AS numbered
      WHERE events.id = numbered.id
    SQL
  end

  def down
    remove_index :events, :position
    remove_column :events, :position
  end
end
