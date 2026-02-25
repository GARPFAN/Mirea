using HorizonSideFix
include("biblio.jl")

function mark_diagonal!(r, side)
    diagonal_side = left(side)
    steps = 0
    
    while !isborder(r, side) && !isborder(r, diagonal_side)
        move!(r, side)
        move!(r, diagonal_side)
        putmarker!(r)
        steps += 1
    end
    
    return steps
end

function move_back_diagonal!(r, side, steps::Int)
    back_side = inverse(side)
    back_diagonal = inverse(left(side))
    
    for i in 1:steps
        move!(r, back_side)
        move!(r, back_diagonal)
    end
end

function mark_x_cross!(r)
    for i in 0:3
        side = HorizonSide(i)
        steps = mark_diagonal!(r, side)
        move_back_diagonal!(r, side, steps)
    end
end

r = Robot("исходник.sit", animate=true)
mark_x_cross!(r)
