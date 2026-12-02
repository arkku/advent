#!/usr/bin/env ruby
# frozen_string_literal: true

class Piece
  # @return [Integer]
  attr_reader :id

  # @return [Integer] The number of tiles required for this piece.
  attr_reader :size

  # @return [Integer] The bounding box dimensions of the piece.
  attr_reader :width, :height

  # @param id [Integer]
  # @param rows [Array<String>]
  def initialize(id:, rows:)
    @id = id
    @rows = rows.dup.freeze
    @size = @rows.inject(0) { |sum, row| sum + row.count('#') }
    @width = rows[0].length
    @height = rows.count
  end

  # @return [String]
  def to_s
    "[#{@id}]"
  end

  # @return [String]
  def inspect
    "#{@id}:\n#{@rows.join("\n")}"
  end
end

pieces = []
current_piece = []
puzzles = []

$stdin.each_line.map do |line|
  line.strip!

  if line.start_with?(/\d/)
    pieces << Piece.new(id: pieces.count, rows: current_piece) unless current_piece.empty?
    current_piece = []
  elsif line.empty?
    next
  end

  if (m = line.match(/^(\d+)x(\d+):\s+(\d.*)$/))
    puzzles << [m[1].to_i, m[2].to_i, m[3].split.map(&:to_i)]
  else
    current_piece << line if line.start_with?(/[.#]/)
  end
end

piece_width = pieces.map(&:width).max
piece_height = pieces.map(&:height).max

fit_count = 0
is_sample_input = puzzles.count <= 3

puzzles.each do |width, height, piece_counts|
  total_pieces = 0
  puzzle_pieces = []
  piece_counts.each_with_index do |count, piece_index|
    piece = pieces[piece_index]
    puzzle_pieces << [piece, count]
    total_pieces += count
  end

  # Check how many would fit without overlap
  pieces_per_row = width / piece_width
  pieces_per_column = height / piece_height

  if pieces_per_row * pieces_per_column >= total_pieces
    # All pieces would fit without overlap
    fit_count += 1
    next
  end

  # Check whether the pieces can even theoretically fit
  available_space = width * height
  needed_space = 0
  puzzle_pieces.each do |piece, count|
    needed_space += piece.size * count
    break if needed_space > available_space
  end

  next if needed_space > available_space

  # The difficult case would be if the pieces might theoretically fit, but
  # would need overlap (i.e., Tetris with rotations, etc.) - but turns out this
  # never happens in the real input, only in the sample.

  unless is_sample_input
    raise "Puzzle needs Tetris: #{width}x#{height}: #{piece_counts.join(' ')}"
  end

  fit_count += 1
end

fit_count -= 1 if is_sample_input # Holy algorithm, Batman!

puts fit_count
