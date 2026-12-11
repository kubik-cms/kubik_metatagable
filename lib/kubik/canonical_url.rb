# frozen_string_literal: true

module Kubik
  # Resolve canonical URLs without a view context (SEO checks, jobs, serializers).
  module CanonicalUrl
    module_function

    def for_record(record, base_url:, view_context: nil)
      return nil unless record

      meta_tag = record.try(:meta_tag)
      if meta_tag&.has_attribute?(:canonical_url_override)
        override = meta_tag.canonical_url_override.presence
        return override if override
      end

      config = KubikMetatagable.configuration
      method_name = config.canonical_url_method
      if method_name.present? && view_context&.respond_to?(method_name)
        return view_context.public_send(method_name)
      end

      host = base_url.to_s.chomp("/")
      routes = Rails.application.routes.url_helpers
      path = config.canonical_path_for(record, routes)
      return nil if path.blank?

      "#{host}#{path}"
    end
  end
end