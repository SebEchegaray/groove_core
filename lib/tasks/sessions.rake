namespace :sessions do
  desc "Import the public tracks of the GrooveCore and founders' SoundCloud profiles"
  task import: :environment do
    failed = false

    SoundcloudImporter.sync_all.each do |label, result|
      if result.is_a?(Hash)
        puts "SoundCloud import (#{label}): #{result[:created]} added, #{result[:updated]} updated, #{result[:removed]} removed."
      else
        failed = true
        warn "SoundCloud import (#{label}) failed: #{result}"
      end
    end

    abort "Some SoundCloud imports failed." if failed
  end
end
