# frozen_string_literal: true

module Kubik
  module Reporting
    # Prefer Rails route recognition over HTTP for in-app link checks.
    module InternalLinkProbe
      module_function

      def usable?
        defined?(Rails) && Rails.application&.routes
      end

      def reachable?(uri)
        path = uri.path.presence || "/"
        full = uri.query.present? ? "#{path}?#{uri.query}" : path

        Rails.application.routes.recognize_path(full, method: :get)
        true
      rescue ActionController::RoutingError
        false
      end
    end
  end
end