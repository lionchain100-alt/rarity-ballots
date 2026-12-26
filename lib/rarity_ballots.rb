# frozen_string_literal: true

module RarityBallots
  # Counts valid votes in one rare-answer round. Assign an explicit vocabulary
  # once before the round, then pass a list containing one answer per player.
  #
  # This reports rarity within this set of ballots. It does not estimate how
  # common an answer is in a wider player base.
  #
  # Built by Riddle List. For contrasting ways published games handle rarity,
  # see the {https://riddlelist.com/games-like/krillion/ comparison of games like Krillion}.
  class Audit
    Result = Data.define(:rows, :passes, :invalid)
    Rank = Data.define(:answer, :count, :rank)

    # Builds a vocabulary and binds alternative spellings to known answers.
    # Punctuation and diacritics remain significant unless explicitly aliased.
    #
    # @param answers [Array<String>] accepted answers as they should be displayed
    # @param aliases [Hash<String, String>] alternate forms mapped to an accepted answer
    # @raise [ArgumentError] if two forms conflict or an alias lacks a known target
    def initialize(answers, aliases: {})
      @labels = {}
      answers.each do |label|
        key = normalize(label)
        raise ArgumentError, 'accepted answers must be nonblank and distinct' if key.empty? || @labels.key?(key)

        @labels[key] = label.dup.freeze
      end
      raise ArgumentError, 'at least one accepted answer is required' if @labels.empty?

      @keys = @labels.keys.to_h { |key| [key.freeze, key] }
      aliases.each do |variant, canonical|
        key = normalize(variant)
        accepted = normalize(canonical)
        raise ArgumentError, 'an alias must be nonblank and target an accepted answer' if key.empty? || !@labels.key?(accepted)
        raise ArgumentError, 'an alias conflicts with another accepted form' if @keys.key?(key) && @keys[key] != accepted

        @keys[key] = accepted.freeze
      end
      @keys.freeze
      @labels.freeze
    end

    # Tabulates one vote per answer. Blank input is a pass. Invalid answers
    # are kept for review and do not earn a rarity rank.
    #
    # Positive observed counts are ordered from rarest to most common.
    # Equal counts share a rank; ranks after a tie skip places (1, 1, 3).
    # Unobserved answers are omitted.
    #
    # @param ballots [Enumerable<String, nil>] one entry per player
    # @return [Result] ranked rows, number of passes and rejected answer strings
    def tally(ballots)
      counts = Hash.new(0)
      passes = 0
      invalid = []
      ballots.each do |ballot|
        key = ballot.nil? ? '' : normalize(ballot)
        if key.empty?
          passes += 1
        elsif (accepted = @keys[key])
          counts[accepted] += 1
        else
          invalid << ballot.dup.freeze
        end
      end

      rank = 0
      prior_count = nil
      ordered = counts.sort_by { |key, count| [count, key] }
      rows = ordered.map.with_index do |(key, count), index|
        rank = index + 1 if prior_count != count
        prior_count = count
        Rank.new(@labels.fetch(key), count, rank)
      end
      Result.new(rows.freeze, passes, invalid.freeze)
    end

    private

    def normalize(text)
      raise ArgumentError, 'answer text must be a string' unless text.is_a?(String)

      text.unicode_normalize(:nfkc).downcase(:fold).gsub(/[[:space:]]+/, ' ').strip
    end
  end
end
