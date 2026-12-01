require 'pqueue'
require_relative '../../common.rb'

input = read_input_lines

# d input

start_at = end_at = nil

board = input.map.with_index do |row, y|
  row.chars.map.with_index do |col, x|
    start_at = [y,x] if col == 'S'
    end_at = [y,x] if col == 'E'
    col
  end
end

def get_neighbors(y, x, size)
  nb = {}

  nb[:s] = [y + 1, x] if y < size - 1
  nb[:n] = [y - 1, x] if y > 0
  nb[:e] = [y, x + 1] if x < size - 1
  nb[:w] = [y, x - 1] if x > 0

  nb
end

def dijkstra(board, start, finish)
  size = board.size

  distance = {}
  prev = {}
  queue = PQueue.new { |a, b| distance[a.first(2)] < distance[b.first(2)] }
  visited = Set.new

  size.times.each do |x|
    size.times.each do |y|
      distance[[y, x]] = Float::INFINITY
      prev[[y, x]] = nil
    end
  end

  distance[start] = 0
  queue.push(start + [:e])

  until queue.empty?
    y, x, direction = queue.pop
    vertex = [y, x]
    visited << vertex + [direction]

    neighbors = get_neighbors(*vertex, size)

    neighbors.each do |dir, neighbor|
      next if visited.member? neighbor + [dir]

      neighbor_tile = board.dig(neighbor[0], neighbor[1])

      next if neighbor_tile == '#'

      score = distance[vertex] + (dir == direction ? 1 : 1001)

      if score < distance[neighbor]
        distance[neighbor] = score
        prev[neighbor] = vertex

        queue.push(neighbor + [dir])
      end
    end
  end

  # Reconstruct path
  cur = finish
  path = [cur]
  while cur = prev[cur]
    path << cur
  end

  [path, distance[finish]]
end

path, distance =  dijkstra(board, start_at, end_at)

solve(1, distance)

# Paint
# board.each_with_index do |row, y|
#   row.each_with_index do |col, x|
#     if path.include?([y, x])
#       print Rainbow(FULL_BLOCK).red
#     else
#       print col
#     end
#   end
#   puts
# end

size = board.size

# Part 2, brute force
benchmark do
  bfs = ->(node, direction, score = 0, path = []) do
    return nil if score > distance
    return path + [end_at] if score == distance && node == end_at

    new_path = path.dup
    new_path << node

    get_neighbors(*node, size).flat_map do |dir, neighbor|
      neighbor_tile = board.dig(neighbor[0], neighbor[1])
      next if neighbor_tile == '#'
      next if new_path.include?(neighbor)

      new_score = dir == direction ? 1 : 1001

      bfs.(neighbor, dir, score + new_score, new_path)
    end.compact
  end

  all_routes = bfs.(start_at, :e).uniq

  solve(2, all_routes.size)
  # Paint
  board.each_with_index do |row, y|
    row.each_with_index do |col, x|
      if all_routes.include?([y, x])
        print Rainbow(FULL_BLOCK).red
      else
        print col
      end
    end
    puts
  end
end

def dijkstra2(board, start, finish)
  size = board.size

  distance = {}
  queue = PQueue.new { |a, b| distance[a.first(2)] < distance[b.first(2)] }
  visited = Set.new

  size.times.each do |x|
    size.times.each do |y|
      distance[[y, x]] = Float::INFINITY
    end
  end

  distance[start] = 0
  queue.push(start + [:e])

  until queue.empty?
    y, x, direction = queue.pop
    vertex = [y, x]
    visited << vertex + [direction]

    neighbors = get_neighbors(*vertex, size)

    neighbors.each do |dir, neighbor|
      next if visited.member? neighbor + [dir]

      neighbor_tile = board.dig(neighbor[0], neighbor[1])

      next if neighbor_tile == '#'

      score = distance[vertex] + (dir == direction ? 1 : 1001)
      puts 'kor' if score == 11048

      if score < distance[neighbor]
        distance[neighbor] = score

        queue.push(neighbor + [dir])
      end
    end
  end

  res = [[0,0]]
end

benchmark do
  res = dijkstra2(board, start_at, end_at)

  board.each_with_index do |row, y|
    row.each_with_index do |col, x|
      if res.include?([y, x])
        print Rainbow(FULL_BLOCK).red
      else
        print col
      end
    end
    puts
  end

  solve(2.5, res.count)
end
