# frozen_string_literal: true

require "uri"

module Kubik
  module Reporting
    # Normalise content-check hosts (browser names, missing ports, loopback for probes).
    module ContentChecksHost
      module_function

      def normalize(host)
        default = default_host_uri
        uri = URI.parse(host.to_s.presence || default.to_s)
        uri.scheme = default.scheme if uri.scheme.blank?
        uri = apply_default_port(uri, default)

        if rewrite_to_loopback?(uri.host)
          return format_uri(loopback_uri(default))
        end

        format_uri(uri)
      rescue URI::InvalidURIError
        format_uri(default)
      end

      def default_host_uri
        configured = KubikMetatagable.configuration.content_checks_default_host
        configured = configured.call if configured.respond_to?(:call)
        URI.parse(configured.presence || "http://127.0.0.1:3000")
      end

      def internal_app_host?(host)
        bare = host.to_s.split(":", 2).first.downcase
        return true if %w[localhost 127.0.0.1 ::1].include?(bare)
        return true if bare == "dt.localhost" || bare.end_with?(".localhost")

        false
      end

      def apply_default_port(uri, default)
        return uri if uri.host.blank?

        implicit_http = uri.scheme == "http" && uri.port == 80
        implicit_https = uri.scheme == "https" && uri.port == 443
        return uri unless implicit_http || implicit_https
        return uri if default.port.blank?
        return uri if default.port == uri.port

        uri.port = default.port
        uri
      end

      def rewrite_to_loopback?(host)
        internal_app_host?(host)
      end

      def loopback_uri(default)
        URI::Generic.build(
          scheme: default.scheme || "http",
          host: "127.0.0.1",
          port: default.port || 3000
        )
      end

      def format_uri(uri)
        uri.to_s.chomp("/")
      end
    end
  end
end