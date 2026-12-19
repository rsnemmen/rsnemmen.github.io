# frozen_string_literal: true

# Bear Blog returns HTTP 404 to requests without a browser-like User-Agent.
# The al_ext_posts gem fetches RSS feeds with HTTParty's default User-Agent,
# so patch the RSS fetcher to send a browser User-Agent and handle failures.
require "al_ext_posts"

module BearFeedUserAgent
  USER_AGENT = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
  REQUEST_TIMEOUT = 20

  def fetch_from_rss(site, src)
    response = HTTParty.get(
      src["rss_url"],
      headers: { "User-Agent" => USER_AGENT },
      timeout: REQUEST_TIMEOUT
    )

    unless response.code.between?(200, 299)
      Jekyll.logger.warn "ExternalPosts:", "Skipping #{src['name']} feed (#{src['rss_url']}): HTTP #{response.code}"
      return
    end

    feed = Feedjira.parse(response.body.to_s)
    process_entries(site, src, feed.entries)
  rescue StandardError => e
    Jekyll.logger.warn "ExternalPosts:", "Error fetching RSS feed from #{src['rss_url']} - #{e.message}"
  end
end

AlExtPosts::ExternalPostsGenerator.prepend(BearFeedUserAgent)
