namespace :sessions do
  desc "Import the public tracks of the GrooveCore SoundCloud profile as Sessions"
  task import: :environment do
    result = SoundcloudImporter.new.call
    puts "SoundCloud import done: #{result[:created]} added, #{result[:updated]} updated, #{result[:removed]} removed."
  rescue SoundcloudImporter::Error => e
    abort "SoundCloud import failed: #{e.message}"
  end
end
