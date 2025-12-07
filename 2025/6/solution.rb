require_relative '../../common.rb'

input = read_input_lines.map(&:split)

p1 = input.transpose.sum do |line|
  *numbers, op =  line
  numbers.map(&:to_i).reduce(&op.to_sym)
end

solve(1, p1)

numbers = read_input.split("\n").map(&:chars)

max_size = numbers.map(&:size).max - 1

numbers = 0.upto(max_size).map do |index|
  numbers.map { |n| n[index] }
end

p2 = numbers.slice_before { |r| r.all? { |n| n.strip.empty? } }.map do |row|
  op = row.map(&:last).find { |o| !o.strip.empty? }

  nums = row.map do |l|
    *ns, _ = l
    ns.join.to_i
  end

  nums.reject(&:zero?).reduce(&op.to_sym)
end.sum

solve(2, p2)
