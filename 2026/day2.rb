#!/usr/bin/env ruby
# frozen_string_literal: true

class Robot
  WAYPOINTS = 'roygbv'.split('').freeze

  # @return [<Array<String>]
  attr_reader :program

  # @return [Array<String>]
  attr_reader :waypoints

  # @param program [Array<String>]
  def initialize(program)
    if program.kind_of? String
      @program = program.strip.split('')
    else
      @program = program
    end
    @position = 0
    @distance = 0
    @waypoints = WAYPOINTS
  end

  # @return [<Integer>]
  def go_to_next(waypoint)
    index = @waypoints[(@position + 1)..].find_index(waypoint)
    if index
      @position += index + 1
      return index + 1
    else
      index = @waypoints[..@position].find_index(waypoint)
      if index
        distance = index + (@waypoints.count - @position)
        @position = index
        return distance
      end
    end
    0
  end

  # @return [<Integer>]
  def execute
    @position = 0
    @distance = 0
    @program.each do |waypoint|
      @distance += go_to_next(waypoint)
    end
    @distance
  end

  # @return [Array<String>]
  def rearrange
    @program.sort_by! do |waypoint|
      index = @waypoints.find_index(waypoint)
      index == 0 ? @waypoints.count : index
    end
    @program.reverse!
  end

end

program = $stdin.read.strip
robot = Robot.new(program)
puts robot.execute

robot.rearrange
puts robot.execute
