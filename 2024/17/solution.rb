require_relative '../../common.rb'

input = read_input
registers, program = input.split("\n\n")
a,b,c = registers.scan(/\d+/).map(&:to_i)
program = program.split(" ").last.split(",").map(&:to_i)

puts [a,b,c].inspect
puts program.inspect

d '-'*79

def process(a, b, c, program)
  pointer = 0

  output = []
  operands = [
    -> { 0 },   # 0
    -> { 1 },   # 1
    -> { 2 },   # 2
    -> { 3 },   # 3
    -> { a },   # 4
    -> { b },   # 5
    -> { c },   # 6
    -> { nil }, # 7
  ]

  instructions = [
    ->(operand) { a = a / 2 ** operands[operand].call }, # 0
    ->(operand) { b ^=  operand }, # 1
    ->(operand) { b = operands[operand].call % 8 }, # 2
    ->(operand) do
      return if a == 0

      # d "Jumping to #{operands[operand].call}"

      pointer = operands[operand].call

      :skip
    end, # 3
    ->(operand) { b ^= c }, # 4
    ->(operand) { output << operands[operand].call % 8 }, # 5
    ->(operand) { b = a / 2 ** operands[operand].call }, # 6
    ->(operand) { c = a / 2 ** operands[operand].call }, # 7
  ]

  cycles = 0

  loop do
    # d "Pointer: #{pointer}"
    opcode, operand = program[pointer..pointer+1]
    break if opcode.nil?

    # d "Processing #{opcode}(#{operand})"

    result = instructions[opcode].call(operand)

    # d "Registers: #{[a,b,c]}"

    # d "Output: #{output.join(',')}"

    pointer += 2 unless result == :skip

    # d '-'*5
    # break if cycles ==33
    cycles += 1
  end

  # d "Registers: #{[a,b,c]}"

  output
end

part1 = process(a, b, c, program).join(',')
process(a, b, c, program)

solve(1, part1)

res = Set.new
(1200..12000).each do |aa|
  result = process(aa, b,  c, program)
  if result.last == 0
    puts aa
    puts aa.to_s(2)
  end
  # puts result.to_s(2)
end

