# Tests for Api::Challenge#monthly_comparison, with Store and MonthlyComparisonService mocked (no database).
# Plain Ruby, no Rails needed:
#   ruby challenge_test.rb
require "minitest/autorun"

# --- Stand-ins for the few Rails pieces the controller uses ---

# ActiveSupport's present? / blank?
class Object
  def blank?
    respond_to?(:empty?) ? empty? : !self
  end

  def present?
    !blank?
  end
end

class String
  def blank?
    strip.empty?
  end
end

# A Rails controller: params from the request, and render, which here just records what it was given
module Api
  class ApplicationController
    attr_accessor :params, :rendered

    def render(json:, status:)
      self.rendered = [status, json]
    end
  end
end

# Mock store lookup: only demo-auckland exists
class Store
  Record = Struct.new(:id, :name)

  def self.find_by(id:)
    Record.new("demo-auckland", "Demo Auckland") if id == "demo-auckland"
  end
end

# Mock service: records what it was called with and returns a contract-shaped payload
class MonthlyComparisonService
  class << self
    attr_accessor :last_args
  end

  def self.new(*args)
    self.last_args = args
    { contract: "frontend-analytics-v2", store_id: args[0], filters_applied: { months: args[1] }, months: [] }
  end
end

require_relative "challenge"

class ChallengeTest < Minitest::Test
  def setup
    MonthlyComparisonService.last_args = nil
  end

  # Calls the action like a request would and returns [status, body]
  def get(params)
    controller = Api::Challenge.new
    controller.params = params
    controller.monthly_comparison
    controller.rendered
  end

  # --- valid requests ---

  def test_months_defaults_to_24
    status, body = get(store_id: "demo-auckland")

    assert_equal :ok, status
    assert_equal 24, body[:filters_applied][:months]
  end

  def test_accepts_36_months
    status, body = get(store_id: "demo-auckland", months: "36")

    assert_equal :ok, status
    assert_equal 36, body[:filters_applied][:months]
  end

  def test_passes_store_months_and_filters_to_the_service
    get(store_id: "demo-auckland", months: "24", category_id: "fiction", channel: "web")

    assert_equal ["demo-auckland", 24, "fiction", "web"], MonthlyComparisonService.last_args
  end

  # --- invalid requests ---

  def test_rejects_months_other_than_24_or_36
    %w[30 12 0 abc].each do |months|
      status, body = get(store_id: "demo-auckland", months: months)

      assert_equal :unprocessable_entity, status, "months=#{months}"
      assert_match(/months must be 24 or 36/, body[:error])
    end
  end

  def test_rejects_an_unknown_store
    status, = get(store_id: "demo-paris")

    assert_equal :unprocessable_entity, status
    assert_nil MonthlyComparisonService.last_args, "the service should not be called"
  end

  def test_rejects_a_missing_store_id
    status, = get({})

    assert_equal :unprocessable_entity, status
  end
end
