require_relative '../../common.rb'

input = read_input_lines.map { |l| l.split(',').map(&:to_i) }

CACHE = {}

Point = Struct.new(:x, :y, :z) do
  def connect(point)
    @connections ||= Set.new
    @connections << point
  end

  def connections(seen = Set.new)
    conns = Set.new([self])

    return conns if !@connections

    conns.merge(other_conns(seen))
  end

  def other_conns(seen)
    CACHE.fetch(seen) do
      @connections.reject { |c| seen.include?(c) }.map do |conn|
        seen << self
        conn.connections(seen)
      end.reduce(Set.new) { |a,b| a.merge(b) }
    end
  end
end

Junction = Struct.new(:a, :b) do
  def distance
    return @distance if @distance

    dx = a.x - b.x
    dy = a.y - b.y
    dz = a.z - b.z
    @distance = Math.sqrt(dx**2 + dy**2 + dz**2)
  end

  def connect
    a.connect(b)
    b.connect(a)
  end
end

benchmark do
  points = input.map { |x, y, z| Point.new(x, y, z) }

  junctions = points.combination(2).map { |a, b|  Junction.new(a, b) }

  junctions.sort_by(&:distance).take(1000).each(&:connect)

  p1 = points.map(&:connections).uniq.map(&:size).sort.last(3).reduce(:*)
  solve(1, p1)
  # took 493.05ms
end

benchmark do
  p2 = 0
  points = input.map { |x, y, z| Point.new(x, y, z) }

  junctions = points.combination(2).map { |a, b|  Junction.new(a, b) }

  junctions.sort_by(&:distance).each do |j|
    j.connect
    if j.a.connections.size == 1000
      puts j.a.x * j.b.x

      break
    end
  end
  # took 652575.14ms
end
