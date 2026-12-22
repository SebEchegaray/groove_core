require "net/http"
require "json"

# Copies the public tracks of the GrooveCore SoundCloud profile, and the tracks
# it reposted, into Session records (title, genre, duration, date, link). The
# player itself is embedded from the track link, so nothing else needs to be
# stored.
#
#   SoundcloudImporter.new.call  # => { created: 1, updated: 0, removed: 0 }
#
# SoundCloud has no public feed of all tracks (the RSS feed only lists tracks
# flagged for podcasts), so this uses the same anonymous API the SoundCloud
# website uses: the profile page exposes a client id, which is then used to
# page through the user's tracks.
class SoundcloudImporter
  PROFILE_URL = "https://soundcloud.com/groove_core".freeze
  API_URL = "https://api-v2.soundcloud.com".freeze
  PAGE_SIZE = 50
  MAX_PAGES = 20 # safety net: 1000 tracks

  class Error < StandardError; end

  # fetcher: ->(url) { response body String }, replaced in tests.
  def initialize(profile_url: PROFILE_URL, fetcher: nil)
    @profile_url = profile_url
    @fetcher = fetcher || method(:http_get)
  end

  def call
    client_id, user_id = discover_credentials
    own = fetch_tracks(user_id, client_id)
    reposts = fetch_reposts(user_id, client_id).reject { |track| own.any? { |mine| mine["id"] == track["id"] } }
    tracks = own + reposts

    result = { created: 0, updated: 0, removed: 0 }
    Session.transaction do
      tracks.each do |track|
        session = Session.find_or_initialize_by(soundcloud_id: track.fetch("id"))
        session.new_record? ? result[:created] += 1 : result[:updated] += 1
        session.update!(attributes_for(track).merge(reposted: reposts.include?(track)))
      end

      # Tracks deleted or made private on SoundCloud disappear here too. An
      # empty result is never trusted, in case SoundCloud answered badly.
      if tracks.any?
        stale = Session.where.not(soundcloud_id: nil).where.not(soundcloud_id: tracks.map { |t| t["id"] })
        result[:removed] = stale.destroy_all.size
      end
    end
    result
  end

  private

  def attributes_for(track)
    {
      title: track.fetch("title"),
      description: track["description"].presence,
      genre: track["genre"].presence,
      duration: Session.format_duration(track["duration"]),
      artist: track.dig("user", "username"),
      soundcloud_url: track.fetch("permalink_url"),
      published_at: track["display_date"] || track["created_at"]
    }
  end

  # The profile page embeds the user id and the client id its own scripts use.
  def discover_credentials
    html = @fetcher.call(@profile_url)
    json = html[/window\.__sc_hydration\s*=\s*(\[.*?\]);\s*<\/script>/m, 1] or
      raise Error, "Could not find SoundCloud profile data at #{@profile_url}"

    hydration = JSON.parse(json).to_h { |entry| [entry["hydratable"], entry["data"]] }
    client_id = hydration.dig("apiClient", "id")
    user_id = hydration.dig("user", "id")
    raise Error, "SoundCloud profile data is missing the client id or user id" unless client_id && user_id

    [client_id, user_id]
  rescue JSON::ParserError => e
    raise Error, "Could not read SoundCloud profile data: #{e.message}"
  end

  def fetch_tracks(user_id, client_id)
    url = "#{API_URL}/users/#{user_id}/tracks?limit=#{PAGE_SIZE}&linked_partitioning=1"
    tracks = []

    MAX_PAGES.times do
      page = JSON.parse(@fetcher.call(with_client_id(url, client_id)))
      tracks.concat(page.fetch("collection"))
      url = page["next_href"]
      break if url.blank? || page["collection"].empty?
    end

    tracks.select { |track| playable?(track) }.uniq { |track| track["id"] }
  rescue JSON::ParserError, KeyError => e
    raise Error, "Unexpected answer from SoundCloud: #{e.message}"
  end

  # Tracks by other artists that the profile reposted. They are in the profile's
  # stream next to its own uploads, as "track-repost" items. Reposted playlists
  # are not imported.
  def fetch_reposts(user_id, client_id)
    url = "#{API_URL}/stream/users/#{user_id}?limit=#{PAGE_SIZE}"
    tracks = []

    MAX_PAGES.times do
      page = JSON.parse(@fetcher.call(with_client_id(url, client_id)))
      page.fetch("collection").each do |item|
        tracks << item["track"] if item["type"] == "track-repost" && item["track"].is_a?(Hash)
      end
      url = page["next_href"]
      break if url.blank? || page["collection"].empty?
    end

    tracks.select { |track| playable?(track) && track["embeddable_by"] != "nobody" }.uniq { |track| track["id"] }
  rescue JSON::ParserError, KeyError => e
    raise Error, "Unexpected answer from SoundCloud: #{e.message}"
  end

  def playable?(track)
    track["kind"] == "track" && track["sharing"] == "public" &&
      track["streamable"] && track["state"] == "finished"
  end

  def with_client_id(url, client_id)
    uri = URI.parse(url)
    params = URI.decode_www_form(uri.query.to_s).reject { |key, _| key == "client_id" }
    uri.query = URI.encode_www_form(params << ["client_id", client_id])
    uri.to_s
  end

  def http_get(url)
    uri = URI.parse(url)
    request = Net::HTTP::Get.new(uri)
    request["User-Agent"] = "Mozilla/5.0 (compatible; GrooveCoreSync/1.0; +https://soundcloud.com/groove_core)"
    request["Accept"] = "application/json, text/html"

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 15) do |http|
      http.request(request)
    end
    raise Error, "SoundCloud answered #{response.code} for #{uri.host}#{uri.path}" unless response.is_a?(Net::HTTPSuccess)

    response.body.to_s.force_encoding(Encoding::UTF_8)
  rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError => e
    raise Error, "Could not reach SoundCloud (#{e.class}): #{e.message}"
  end
end
