require_relative '../../common.rb'

board = read_input_lines.map(&:chars)

p1 = 0

board.each.with_index do |row, y|
  row.each.with_index do |col, x|
    if col == 'S' && board[y+1][x] == '.'
      board[y+1][x] = '|'
    elsif col == '^' && board[y-1][x] == '|'
      board[y+1][x-1] = '|'
      board[y+1][x+1] = '|'
      p1 +=1
    elsif col == '.' && board[y-1][x] == '|'
      board[y][x] = '|'
    end
  end
end

board.each do |l|
 d l.join
end

solve(1, p1)

board = board.reverse

p2 = 0

board.each.with_index do |row, y|
  row.each.with_index do |col, x|
   if col == '|'
     if y == 0
       board[y][x] = 1
     else
       prev = board[y-1][x]
       board[y][x] = prev
     end
   elsif col == '^'
     board[y][x] = board[y-1][x-1] + board[y-1][x+1]
   elsif col == 'S'
     board[y][x] = p2 = board[y-1][x]
   end
 end
end

board.each do |l|
 d l.join
end

solve(2, p2)
