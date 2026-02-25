using HorizonSideFix
include("biblio.jl")

function mark_perimeter_and_return!(r::Robot)
    x, y = bikinibottom(r)
    
    sides = [Ost, Nord, West, Sud]
    for side in sides
        move_to_border_paint!(r,side)
    end
    
    turnbase!(r, x, y)
end

r = Robot("исходник.sit", animate=true)
mark_perimeter_and_return!(r)