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

Session.find_or_create_by!(title: "Session 1") do |session|
  session.description = "Description for Session 1"
  session.genre = "Electronic"
  session.duration = "1:30:00"
  session.artist = "Artist Name"
  session.soundcloud_embed_code = '<iframe width="100%" height="20" scrolling="no" frameborder="no" allow="autoplay" src="https://w.soundcloud.com/player/?url=https%3A//api.soundcloud.com/tracks/1609408206&color=%23ff5500&inverse=false&auto_play=false&show_user=true"></iframe><div style="font-size: 10px; color: #cccccc;line-break: anywhere;word-break: normal;overflow: hidden;white-space: nowrap;text-overflow: ellipsis; font-family: Interstate,Lucida Grande,Lucida Sans Unicode,Lucida Sans,Garuda,Verdana,Tahoma,sans-serif;font-weight: 100;"><a href="https://soundcloud.com/groove-core" title="GROOVE CORE" target="_blank" style="color: #cccccc; text-decoration: none;">GROOVE CORE</a> · <a href="https://soundcloud.com/groove-core/bunkersession2" title="Tomas B2B Just Seba at GROOVE CORE Bunker Session 2" target="_blank" style="color: #cccccc; text-decoration: none;">Tomas B2B Just Seba at GROOVE CORE Bunker Session 2</a></div>'
end

Showcase.find_or_create_by!(title: "Showcase 1") do |showcase|
  showcase.description = "Description for Showcase 1"
  showcase.location = "Location 3"
  showcase.location_link = "Link to Location"
  showcase.dj_lineup = "DJ 1, DJ 2"
end
