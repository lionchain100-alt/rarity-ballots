# frozen_string_literal: true

require_relative '../lib/rarity_ballots'

def assert_equal(want, got)
  raise "expected #{want.inspect}; got #{got.inspect}" unless got == want
end

def assert_argument_error
  yield
  raise 'expected an ArgumentError'
rescue ArgumentError
  true
end

audit = RarityBallots::Audit.new(%w[Mercury Venus Earth Mars], aliases: { 'our world' => 'Earth' })
ballots = [' mercury ', 'MERCURY', 'Venus', 'our  world', 'Pluto', '', nil]
result = audit.tally(ballots)
assert_equal([['Earth', 1, 1], ['Venus', 1, 1], ['Mercury', 2, 3]], result.rows.map { |r| [r.answer, r.count, r.rank] })
assert_equal(2, result.passes)
assert_equal(['Pluto'], result.invalid)
assert_equal([], audit.tally([]).rows)

letters = RarityBallots::Audit.new(['Café', 'Cafe'])
assert_equal([['Cafe', 1], ['Café', 1]], letters.tally(["CAFÉ", 'Cafe']).rows.map { |r| [r.answer, r.count] })
assert_argument_error { RarityBallots::Audit.new(['Earth', 'ＥＡＲＴＨ']) }
assert_argument_error { RarityBallots::Audit.new(%w[Mercury Venus], aliases: { 'MERCURY' => 'Venus' }) }
assert_argument_error { RarityBallots::Audit.new(['Mercury'], aliases: { 'morning star' => 'Venus' }) }
assert_argument_error { audit.tally([123]) }
puts '9 checks passed'
