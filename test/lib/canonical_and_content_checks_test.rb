# frozen_string_literal: true

require "test_helper"

class CanonicalAndContentChecksTest < ActiveSupport::TestCase
  setup do
    KubikMetatagable.configure do |config|
      config.register_canonical_path("Example") do |record, _routes|
        "/examples/#{record.id}"
      end
    end
  end

  test "canonical url uses register_canonical_path when override blank" do
    example = examples(:one)
    example.build_meta_tag(title_tag: "Hello")
    example.save!

    href = Kubik::CanonicalUrl.for_record(example, base_url: "https://example.test")
    assert_equal "https://example.test/examples/#{example.id}", href
  end

  test "seo canonical linter passes without rendered link when default url resolves" do
    example = examples(:one)
    example.build_meta_tag(title_tag: "Hello")
    example.save!

    report = Kubik::Reporting::SeoReport.new(example, host: "https://example.test")
    meta = example.meta_tag
    linter = report.send(:evaluate_canonical_from_meta, meta)

    assert_equal :green, linter[:status]
  end

  test "seo canonical linter passes when rendered link missing but default url resolves" do
    example = examples(:one)
    example.build_meta_tag(title_tag: "Hello")
    example.save!

    report = Kubik::Reporting::SeoReport.new(example, host: "https://example.test")
    linter = report.send(:evaluate_canonical, nil)

    assert_equal :green, linter[:status]
  end

  test "content checks host normalizes localhost hostname to loopback with default port" do
    KubikMetatagable.configure do |config|
      config.content_checks_default_host = "http://dt.localhost:3000"
    end

    normalized = Kubik::Reporting::ContentChecksHost.normalize("http://dt.localhost")
    assert_equal "http://127.0.0.1:3000", normalized
  end

  test "persisted payload is stale when checker version is older" do
    payload = { "checker_version" => 1, "host" => "http://127.0.0.1:3000" }
    KubikMetatagable.configure do |config|
      config.content_checks_checker_version = 2
    end

    assert Kubik::Reporting::Persistence.stale_payload?(payload)
  end
end