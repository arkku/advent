#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../coords'

class Map
  # @param array_of_rows [Array<Array<String>>]
  def initialize(array_of_rows)
    @map = array_of_rows.map(&:dup)
  end

  # @return [Integer]
  def width
    @map[0].count
  end

  # @return [Integer]
  def height
    @map.count
  end

  # @return [Boolean]
  def include?(coords)
    coords.x >= 0 && coords.y >= 0 && coords.x < width && coords.y < height
  end

  # @param coords [Coords]
  # @return [String]
  def [](coords)
    return nil if coords.y < 0
    row = @map[coords.y]
    return nil unless row && coords.x >= 0
    row[coords.x]
  end

  # @param coords [Coords]
  # @param value [String]
  # @return [String]
  def []=(coords, value)
    return if coords.y < 0 || coords.x < 0
    row = @map[coords.y]
    return unless row && coords.x < row.count
    row[coords.x] = value
  end

  # @param coords [Coords]
  # @return [Boolean]
  def tree_at?(coords)
    self[coords] == '#'
  end

  # @yield [coords]
  # @yieldparam coords [Coords]
  # @return [Enumerator<Coords>, self]
  def each_tree_coords
    return enum_for(:each_tree_coords) unless block_given?
    @map.each_with_index do |row, y|
      row.each_with_index do |cell, x|
        if cell == '#'
          yield Coords.new(x, y).freeze
        end
      end
    end
    self
  end

  # @return [String]
  def to_s
    @map.map(&:join).join("\n")
  end
end

class Coords
  # @param other [Coords]
  # @return [Integer, nil]
  def aligned_distance(other)
    if x == other.x
      y > other.y ? (y - other.y) : (other.y - y)
    elsif y == other.y
      x > other.x ? (x - other.x) : (other.x - x)
    else
      nil
    end
  end
end

map = []

$stdin.each_line do |line|
  map << line.strip.chars
end

map = Map.new(map)
trees = map.each_tree_coords.to_a

squares = Set.new

trees.each_with_index do |tree, i|
  other_trees = trees[(i + 1)..]
  other_trees.each do |other|
    distance = tree.aligned_distance(other)
    next if distance.nil?
    break if other.y > tree.y

    # We can just consider squares with the corners in this order:
    # tree   other
    # a      b
    a = Coords.new(x: tree.x, y: tree.y + distance)
    b = Coords.new(x: other.x, y: tree.y + distance)
    if map.tree_at?(a) && map.tree_at?(b)
      squares << [tree, other, a, b]
    end
  end
end

puts squares.count

trees.each_with_index do |tree, i|
  other_trees = trees[(i + 1)..]
  other_trees.each do |other|
    # Again we'll consider only squares where `tree` is top left and
    # `other` is the next corner clockwise
    next if other.x <= tree.x

    delta = other - tree
    rotation = Coords.new(x: -delta.y, y: delta.x).freeze
    a = tree + rotation
    b = other + rotation

    if map.tree_at?(a) && map.tree_at?(b)
      squares << [tree, other, a, b]
    end
  end
end

puts squares.count
