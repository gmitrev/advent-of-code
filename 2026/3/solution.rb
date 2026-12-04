require_relative '../../common.rb'

input = read_input
board =  input.split.map(&:chars)

lines = []
board.each_with_index do |b, y|
  seen = []

  b.each_with_index do |a, x|
    if a == '#'
      point = [y, x]

      seen.each do |prev|
        lines << [prev, point]
      end

      seen << point
    end
  end
end

squares = 0

lines.each do |y, x|
  dist = x[1] - y[1]

  yy = [y[0] + dist, y[1]]
  xx = [y[0] + dist, y[1] + dist]

  a = board.dig(*yy)
  b = board.dig(*xx)

  if a == '#' && b == '#'
    # i [y, x]
    # i [yy, xx]
    squares += 1
  end
end

solve(1, squares)

def display(board)
  board.each do |line|
    puts line.join
  end
  puts
end

display(board)
queue = []
trees = Set.new
Tree = Struct.new(:y, :x) do
  def inspect
    "T: #{[y, x]}"
  end
end

board.each_with_index do |b, y|
  b.each_with_index do |a, x|
    if a == '#'
      tree = Tree.new(y, x)
      queue << tree
      trees << tree
    end
  end
end

squares = 0

benchmark do
  queue.each do |a|
    candidates = trees.select { |t| t.x > a.x && t.y >= a.y }

    candidates.each do |b|
      c0 = a.y + (b.x - a.x)
      c1 = a.x - (b.y - a.y)

      d0 = b.y + (b.x - a.x)
      d1 = b.x - (b.y - a.y)

      c = trees.any? { |tree| tree.y == c0 && tree.x == c1 }
      d = trees.any? { |tree| tree.y == d0 && tree.x == d1 }

      squares += 1 if c && d
    end
  end
end

solve(2, squares)
