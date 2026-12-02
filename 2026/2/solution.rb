require_relative '../../common.rb'

program = read_input.strip

DIST  = { 'r' => 0, 'o' => 1, 'y' => 2, 'g' => 3, 'b' => 4, 'v' => 5 }

def run(program)
  pos = 0
  char = 'r'

  program.chars.each do |c|
    a = DIST[c]
    b = DIST[char]

    travel = a > b ? a - b : 6 - (b - a)

    pos += travel
    char = c
  end

  pos
end
solve 1, run(program)

tally = program.chars.tally

blocks = tally.map { |k, v| k * v }

permutations = blocks.permutation.map(&:join)

program = permutations.max_by do |program|
  run(program)
end

solve 2, run(program)
