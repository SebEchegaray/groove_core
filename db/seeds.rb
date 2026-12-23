PAST_EVENTS_MEDIA_DIR = Pathname.new(
  ENV.fetch("PAST_EVENTS_MEDIA_DIR", "/Users/mac/Desktop/GrooveCore Photos - PastEvents")
)
PHOTO_EXTENSIONS = %w[.jpg .jpeg].freeze
VIDEO_EXTENSIONS = %w[.mp4].freeze

{ "just_seba_gc" => "Trancepro1!", "tomas_gc" => "Tomas1!" }.each do |username, password|
  User.find_or_create_by!(username: username) { |user| user.password = password }
end

# Events shown on the homepage and the Events page, highest position first.
# This array runs oldest to newest: the last entry appears at the top (the
# homepage shows the first Event::HOMEPAGE_LIMIT). Dates can be added later.
# The optional third value is the hero image in the bucket's Images/ folder.
LISTED_EVENTS = [
  ["GrooveCore In The Bush", "Melbourne, VIC", "in_the_bush.JPG"],
  ["GrooveCore @ Angel Bar", "Melbourne, VIC", "angel_bar.JPG"],
  ["GrooveCore @ The Belfry Bar", "Fitzroy, VIC", "belfry.JPG"],
  ["GrooveCore @ The Bergy Seltzer", "Brunswick, VIC"],
  ["GrooveCore Sundays @ The Belfry Bar", "Fitzroy, VIC", "belfry_sundays.JPG"],
  ["GrooveCore @ Kalyx Culture", "Randwick, NSW"],
  ["GrooveCore Presents Break The Monotony @ Kalyx Culture", "Randwick, NSW"],
  ["GrooveCore @ Grooves Del Sol - Kevin Di Serna", "Albury, VIC"],
  ["GrooveCore Showcase @ The Globe", "Albury, VIC", "the_globe.heic"],
  ["GrooveCore Sundays @ The Lucky Cat", "Darlinghurst, NSW"]
].freeze

LISTED_EVENTS.each.with_index(1) do |(title, location, hero_image), position|
  event = Event.find_or_initialize_by(title: title)
  event.update!(location: location, listed: true, position: position)

  if hero_image && ActiveStorage::Blob.service.respond_to?(:bucket)
    event.import_hero_image(hero_image)
  end
end

# Events created below only hold past event photos, so they stay unlisted.
if PAST_EVENTS_MEDIA_DIR.directory?
  PAST_EVENTS_MEDIA_DIR.glob("**/*").select(&:file?).group_by(&:dirname).each do |directory, files|
    event = Event.find_or_create_by!(title: directory.basename.to_s)
    past_event = event.past_events.first_or_create!
    next if past_event.photos.attached? || past_event.videos.attached?

    files.each do |file|
      attachments = case file.extname.downcase
                    when *PHOTO_EXTENSIONS then past_event.photos
                    when *VIDEO_EXTENSIONS then past_event.videos
                    end
      next unless attachments

      file.open { |io| attachments.attach(io: io, filename: file.basename.to_s) }
    end
  end
else
  puts "Skipping past event media: #{PAST_EVENTS_MEDIA_DIR} not found"
end

# Sessions come from SoundCloud: the GrooveCore profile (soundcloud.com/groove_core)
# for the Sessions pages, and each founder's profile for their own page. Remove
# the old placeholder row, then import. Needs network access, so a failure is
# only reported; run `bin/rails sessions:import` to retry.
Session.where(soundcloud_url: nil, title: "Session 1").destroy_all
SoundcloudImporter.sync_all.each do |label, result|
  if result.is_a?(Hash)
    puts "Sessions imported from SoundCloud (#{label}): #{result[:created]} added, #{result[:updated]} updated, #{result[:removed]} removed"
  else
    puts "Skipped SoundCloud import for #{label} (#{result}). Run `bin/rails sessions:import` later."
  end
end

Showcase.find_or_create_by!(title: "Showcase 1") do |showcase|
  showcase.description = "Description for Showcase 1"
  showcase.location = "Location 3"
  showcase.location_link = "Link to Location"
  showcase.dj_lineup = "DJ 1, DJ 2"
end
