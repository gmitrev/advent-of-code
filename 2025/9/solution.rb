require_relative '../../common.rb'
require 'perfect-shape'
require 'ruby-progressbar'

points = read_input_lines.map { |h| h.split(',').map(&:to_i) }.to_set

perms = points.to_a.combination(2)

benchmark do
  part1 = perms.map do |a, b|
    x = a.first.abs - b.first.abs
    y = a.last.abs - b.last.abs

    x.succ * y.succ
  end.max

  solve(1, part1)
end

outer_points = Set.new

points.each do |point|
  # right
  points_on_right = points.select { |x, y| [x, y] != point && x > point[0] && y == point[1] }
  closest = points_on_right.min_by(&:first)

  if closest
    (point.first.succ...closest.first).each do |x|
      outer_points << [x, point[1]]
    end
  end

  # below
  # 7 1 => 7 3
  points_below = points.select { |x, y| [x, y] != point && y > point[1] && x == point[0] }

  closest = points_below.min_by(&:last)

  if closest
    (point.last.succ...closest.last).each do |y|
      outer_points << [point[0], y]
    end
  end
end

polygon = PerfectShape::Polygon.new(points: points.to_a)

11.times do |y|
  14.times do |x|
   if points.member?([x, y])
      print "#"
    elsif outer_points.member?([x, y])
      print "X"
    elsif polygon.contain?(x, y)
      print "o"
    else
      print "."
    end
  end
  puts
end

CACHE = {}


max = points.to_a.flatten.max
progress = ProgressBar.create(format: "%a %e %c/%C %b\u{15E7}%i %P%% %t", progress_mark: ' ', remainder_mark: "\u{FF65}", total: max ** 2)

max.times do |x|
  max.times do |y|
    point = [x, y]
    if points.member?(point)
      CACHE[point] = true
    elsif outer_points.member?(point)
      CACHE[point] = true
    elsif polygon.contain?(point)
      CACHE[point] = true
    end
    progress.increment
  end
end

inside_polygon = -> (pts) do
  pts.all? do |point|
    cached = CACHE.fetch(point, nil)

    if cached != nil
      cached
    else
      val = false

      val = true if points.member?(point)
      val = true if outer_points.member?(point)
      val = true if polygon.contain?(point)

      CACHE[point] = val

      val
    end
  end
end

inside = {}

def edge_points(point1, point2)
  point3 = [point2[0], point1[1]]
  point4 = [point1[0], point2[1]]

  corners = [point1, point2, point3, point4]

  xmin, xmax = corners.map(&:first).minmax
  ymin, ymax = corners.map(&:last).minmax

  (xmin..xmax).flat_map do |x|
    (ymin..ymax).map { |y| [x, y] }
  end
end

benchmark do
  progress = ProgressBar.create(format: "%a %e %c/%C %b\u{15E7}%i %P%% %t", progress_mark: ' ', remainder_mark: "\u{FF65}", total: perms.count)

  part2 = perms.map do |a, b|
    progress.increment
    square = edge_points(a, b)

    next 0 unless inside_polygon.(square)

    x = (a.first.abs - b.first.abs).abs
    y = (a.last.abs - b.last.abs).abs

    x.succ * y.succ
  end.max

  solve(2, part2)
end
