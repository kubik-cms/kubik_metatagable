# frozen_string_literal: true

module Kubik
  module SeoHelper
    def kubik_share_enabled?
      meta_tag = kubik_current_meta_tag
      return true if meta_tag.nil?
      return true unless meta_tag.has_attribute?(:share_enabled)

      meta_tag.share_enabled?
    end

    def kubik_robots_meta_content
      meta_tag = kubik_current_meta_tag
      return nil unless meta_tag&.has_attribute?(:robots_noindex)

      meta_tag.robots_meta_content
    end

    # JSON-LD should not be emitted when the page is hidden from crawlers (noindex).
    def kubik_structured_data_enabled?
      record = @kubik_metatagable || @kubik_structured_data_subject
      meta = record&.meta_tag
      return true unless meta
      return true unless meta.has_attribute?(:robots_noindex)

      !meta.robots_noindex?
    end

    def kubik_canonical_href
      record = @kubik_metatagable
      return nil unless record

      Kubik::CanonicalUrl.for_record(
        record,
        base_url: request.base_url,
        view_context: self
      )
    end

    private

    def kubik_current_meta_tag
      @kubik_metatagable&.meta_tag
    end
  end
end
