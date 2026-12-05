#!/usr/bin/env ruby
# frozen_string_literal: true

class Button
  # @return [String]
  attr_reader :label

  # @param label [String]
  def initialize(label)
    @label = label.strip("[] \n").freeze

    @function =
      case @label
      when 'bksp'
        -> number { number / 10 }
      when 'oct'
        -> number { number.to_s(8).to_i }
      when /^\*/
        digit = @label[1..].to_i
        -> number { number * digit }
      when /^\//
        digit = @label[1..].to_i
        -> number { number / digit }
      when /->/
        fields = @label.split('->')
        -> number { number.to_s.gsub(*fields).to_i }
      else
        digit = @label.to_i
        -> number { (number * 10) + digit }
      end
  end

  # @param number [Integer]
  # @return [Integer]
  def apply(number)
    @function.call(number)
  end

  # @return [String]
  def to_s
    "[#{@label}]"
  end

  # @return [String]
  def inspect
    to_s
  end
end

buttons = []

$stdin.each_line.map do |line|
  line.strip.split.each do |field|
    buttons << Button.new(field)
  end
end

seen = {}
seen[0] = []

1.upto(3) do |button_count|
  buttons.repeated_permutation(button_count) do |combination|
    number = combination.inject(0) do |number, button|
      button.apply(number)
    end
    next if seen.include? number
    seen[number] = combination
  end
end

if seen.count < 50
  seen.sort.each do |number, combination|
    puts "#{number}: #{combination.empty? ? '(no buttons pushed)' : combination.join}"
  end
end

sum = seen.keys.inject(0, &:+)
puts sum

frontier = seen.keys
until frontier.empty?
  number = frontier.shift
  buttons.each do |button|
    next_number = button.apply(number)
    if next_number <= 9999 && !seen.include?(next_number)
      seen[next_number] = seen[number] + [button]
      frontier.push(next_number)
    end
  end
end

sum = seen.keys.inject(0, &:+)
puts sum
