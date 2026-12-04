#!/usr/bin/env ruby
# frozen_string_literal: true

barcodes = $stdin.each_line.map do |line|
  line.strip.chars
end

# Can the barcode be printed with the given number of instructions?
# @param barcode [Array<String>]
# @param instructions_count [Integer]
# @param debug [Boolean]
# @return [Boolean]
def can_be_printed(barcode:, instructions_count:, debug: false)
  expectation = ['?'] * instructions_count

  barcode.each_slice(instructions_count) do |chunk|
    expectation.each_with_index do |expected_color, index|
      break if index >= chunk.count # Extra instructions at the end are ignored

      color = chunk[index]
      next if color == '?' || color == expected_color

      if expected_color == '?'
        # The expected color in this "slot" becomes locked to the actual color
        expectation[index] = color
      else
        return false
      end
    end
  end

  puts "#{barcode.join} <- #{expectation.join} (#{instructions_count})" if debug

  true
end

# Brute force tries every possible cost in order, returns the min passing.
# @param barcode [Array<String>]
# @param debug [Boolean]
# @return [Integer]
def min_cost(barcode:, debug: false)
  1.upto(barcode.count) do |cost|
    return cost if can_be_printed(barcode: barcode, instructions_count: cost, debug: debug)
  end
  nil
end

total_cost = barcodes.inject(0) do |sum, barcode|
  sum + min_cost(barcode: barcode, debug: barcodes.count < 10)
end

puts total_cost

puts min_cost(barcode: barcodes.flatten)
