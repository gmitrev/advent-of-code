require_relative '../../common.rb'

input = read_input.each_line.map { |a| a.strip.to_i }
solve 1, input.tally.sort_by { |k, v| v }.reverse.first(3).map(&:first).reduce(&:*)


solve 2, input.tally.sort_by { |k, v| v }.first(3).map(&:first).reduce(&:*)
