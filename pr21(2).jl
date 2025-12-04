using HorizonSideFix
include("biblio.jl")
r=Robot("16.sit",animate=true)

# попытка подвинуться в сторону
function try_move!(r,side)
    if !isborder(r,side)
        move!(r,side)
        return true
    else 
        return false
    end
end

function move_obhod!(r,side)
    n=0
    if !try_move!(r,side)
        while isborder(r,side)
            move!(r,left(side))
            n+=1 
            if isborder(r,left(side)) && isborder(r,side)
                moven!(r,right(side),n)
                return false
            end
        end
        move!(r,side)
        moven!(r,right(side),n)
    end
    return true
end

function arrow!(r,side)
    while move_obhod!(r,side)
        putmarker!(r)
    end
end
function moveback_obhod!(r,side)
    while ismarker(r) && move_obhod!(r,side)
    end
end

function cross(r)
    for i in 0:3
        arrow!(r,HorizonSide(i))
        moveback_obhod!(r,inverse(HorizonSide(i)))
    end
end
cross(r)
#arrow!(r,Nord)
#moveback_ninja!(r,Sud)