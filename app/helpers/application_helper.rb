module ApplicationHelper
  SITE_NAME = "GrooveCore".freeze
  DEFAULT_TITLE = "GrooveCore – Underground Electronic Music Events".freeze
  DEFAULT_DESCRIPTION = "GrooveCore is an underground electronic music label. " \
                        "Find our events, sessions and showcases across Melbourne, Albury and Sydney.".freeze

  # Pages set their own title with `content_for :title`.
  def page_title
    content_for(:title).presence || DEFAULT_TITLE
  end

  # Pages set their own description with `content_for :meta_description`.
  def page_description
    content_for(:meta_description).presence || DEFAULT_DESCRIPTION
  end

  def canonical_url
    request.base_url + request.path
  end
end
