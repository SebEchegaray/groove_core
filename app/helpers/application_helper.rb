module ApplicationHelper
  SITE_NAME = "GrooveCore".freeze
  DEFAULT_TITLE = "GrooveCore – Underground Electronic Music Events".freeze
  DEFAULT_DESCRIPTION = "GrooveCore is an underground electronic music label. " \
                        "Find our events, sessions and showcases across Melbourne, Albury and Sydney.".freeze

  SOUNDCLOUD_URL = "https://soundcloud.com/groove_core".freeze
  INSTAGRAM_URL = "https://www.instagram.com/groove_core/".freeze
  VITA_URL = "https://www.vitasoftwaredevelopment.com".freeze

  # SoundCloud player for a session. Loaded lazily (see lazy_embed_controller),
  # so the address goes in data-src instead of src.
  def soundcloud_player_src(session)
    query = {
      url: session.soundcloud_url,
      color: "#ffffff",
      auto_play: false,
      hide_related: true,
      show_comments: false,
      show_user: true,
      show_reposts: false,
      show_teaser: false,
      visual: false
    }
    "https://w.soundcloud.com/player/?#{query.to_query}"
  end

  # "17 Sep 2023 · House · 1:28:22" for the line under a session title. Tracks
  # GrooveCore reposted from other artists end with "Reposted from Tomas".
  # `repost_label: false` leaves that out (on a founder's own page).
  def session_details(session, repost_label: true)
    date = session.published_at&.strftime("%-d %b %Y")
    repost = ["Reposted", session.artist.presence && "from #{session.artist}"].compact.join(" ") if repost_label && session.reposted?
    [date, session.genre.presence, session.duration.presence, repost].compact
  end

  # Pages set their own title with `content_for :title`.
  def page_title
    content_for(:title).presence || DEFAULT_TITLE
  end

  # Pages set their own description with `content_for :meta_description`.
  def page_description
    content_for(:meta_description).presence || DEFAULT_DESCRIPTION
  end

  # Value for a nav link's aria-current: "page" on the link's own page, "true"
  # on other pages in the same section (e.g. an event page for Events).
  def nav_current(path, section: false)
    if current_page?(path)
      "page"
    elsif section
      "true"
    end
  end

  # Pages can override it with `content_for :canonical`.
  def canonical_url
    content_for(:canonical).presence || request.base_url + request.path
  end

  # Pages with their own image (e.g. an event hero) set `content_for :og_image`.
  def og_image_url
    content_for(:og_image).presence || image_url("logos/GrooveCore_Logo.png")
  end
end
