# Rarity Ballots

Count responses for a rare-answer trivia round without giving unrecognized
answers or passes a bonus. Explicit variants are merged into one accepted
answer, and ties use competition ranks.

Requires Ruby 3.2 or newer. It has no external dependencies.

```ruby
require_relative 'lib/rarity_ballots'
audit = RarityBallots::Audit.new(%w[Mercury Venus Earth], aliases: { 'our world' => 'Earth' })
result = audit.tally(['Mercury', ' mercury ', 'Venus', 'our world', 'Pluto', nil])
puts result.rows.map(&:to_h)
# Earth and Venus share rank 1. Mercury has rank 3.
```

Rarity describes these ballots only. An omitted or invalid answer is reported
separately, and accepted answers which nobody submitted are omitted from the
ranking. Accents and punctuation remain meaningful unless an alias explicitly
joins the forms.

Run `ruby test/test_rarity_ballots.rb` to check the synthetic examples. Created
for puzzle hosts by Riddle List with AI assistance. MIT licensed.
