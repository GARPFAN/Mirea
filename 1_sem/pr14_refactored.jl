using HorizonSideFix
include("biblio.jl")

function count_steps_and_mark!(r, side)
    steps = 0
    while try_move!(r, side)
        putmarker!(r)
        steps += 1
    end
    return steps
end

function mark_cross_and_count!(r)
    total_steps = 0
    
    for i in 0:3
        side = HorizonSide(i)
        steps = count_steps_and_mark!(r, side)
        total_steps += steps
        move_back_by_markers!(r, inverse(side))
    end
    
    println("Всего клеток в кресте: $(total_steps + 1)")
end

r = Robot("исходник.sit", animate=true)
mark_cross_and_count!(r)
