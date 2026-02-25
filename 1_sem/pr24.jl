using HorizonSideFix
r=Robot("24.sit", animate=true)
include("biblio.jl")

function bikinibottom!(r)
    while !isborder(r,Sud) || !isborder(r,West)
        try_move!(r,Sud)
        try_move!(r,West)
    end
end

function left(side::HorizonSide)
    return HorizonSide(mod(Int64(side)+1,4))
end

function right(side::HorizonSide)
    return HorizonSide(mod(Int64(side)+3,4))
end

function move_if_border!(r,side,bordside)
    if !isborder(r,side) && isborder(r,bordside)
        move!(r,side)
        return true
    else
        return false
    end
end

function move_to_border_paint!(r,side)
    putmarker!(r)
    while isborder(r,side)==false
        move!(r,side)
        putmarker!(r)
    end
end

function zmeya_24!(r,side)
    for i in 0:20
        while !isborder(r,side)
            if isborder(r,Nord)
                return true, side
            end
            move!(r,side)
        end
        if isborder(r,Ost)
            side = razvorot_left!(r,Ost)
        elseif isborder(r,West)
            side = razvorot_right!(r,West)
        end

    end
end
function razvorot_left!(r,side)
    move!(r,left(side))
    return inverse(side)
end
function razvorot_right!(r,side)
    move!(r,right(side))
    return inverse(side)
end

function ext_bordur!(r)
    for i in (Ost,Nord,West,Sud)
        move_to_border_paint!(r,i)
    end
end

function move_if_border!(r,side)
    if isborder(r, left(side)) || isborder(r,right(side))
        move!(r,side)
    end
end

function wall_paint!(r,side)
    while isborder(r,left(side)) || isborder(r,right(side))
        putmarker!(r)
        move!(r,side)
    end
    putmarker!(r)
end

function int_bordur!(r,side)
    wall_paint!(r,side)
    for i in 0:2
        side=right(side)
        move!(r,side)
        wall_paint!(r,side)
    end
end

function ext_int_bordur(r,side)
    bikinibottom!(r)
    ext_bordur!(r)
    side1 = zmeya_24!(r,Ost)[2]
    int_bordur!(r,side1)
end
ext_int_bordur(r,Ost)


