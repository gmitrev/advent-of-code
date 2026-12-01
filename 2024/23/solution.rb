require_relative '../../common.rb'
# https://en.wikipedia.org/wiki/Bron%E2%80%93Kerbosch_algorithm
# https://en.wikipedia.org/wiki/Clique_problem

input = read_input_lines

class Node
  attr_reader :connections, :identifier, :networks

  def initialize(identifier)
    @identifier = identifier
    @networks = Set.new
    @connections = Set.new
  end

  def connect(node)
    @connections << node
  end

  def add_network(network)
    @networks << network
  end

  def inspect
    "(#{identifier} => #{connections.map(&:identifier)})"
  end
end

class Network
  def initialize
    @nodes = Set.new
  end

  def members
    @nodes
  end

  def add_members(*members)
    members.each do |member|
      @nodes << member
      member.add_network(self)
    end
  end
end

nodes = {}

input.each do |i|
  n1, n2 = i.split('-')
  node1 = nodes[n1] || Node.new(n1)
  nodes[n1] = node1

  node2 = nodes[n2] || Node.new(n2)
  nodes[n2] = node2

  node1.connect(node2)
  node2.connect(node1)

  # create Network
  nw = Network.new
  nw.add_members(node1, node2)
end

i nodes.values.first.networks.first
