#!/usr/bin/env ruby
# frozen_string_literal: true

identifier_count = {}
identifier_count.default = 0

$stdin.each_line.map do |line|
  identifier_count[line.to_i] += 1
end

sorted_by_count = identifier_count.sort { |a, b| b[1] <=> a[1] }.map(&:first)

puts sorted_by_count.first(3).reduce(1) { |product, value| product * value }
puts sorted_by_count.last(3).reduce(1) { |product, value| product * value }
