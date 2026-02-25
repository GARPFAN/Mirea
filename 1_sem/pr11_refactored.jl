using HorizonSideFix
include("biblio.jl")

function fill_field_snake!(r::Robot)
    x, y = bikinibottom(r)
    while !isborder(r, Ost)
        if isborder(r, Nord)
            move_to_border_paint!(r, Sud)
        else
            move_to_border_paint!(r, Nord)
        end
        if !isborder(r, Ost)
            move!(r, Ost)
        end
    end
    if isborder(r, Nord)
        move_to_border_paint!(r, Sud)
    else
        move_to_border_paint!(r, Nord)
    end
    turnbase(r, x, y)
end

r = Robot("исходник.sit", animate=true)
fill_field_snake!(r)
