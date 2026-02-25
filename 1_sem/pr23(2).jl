r=Robot("16.sit",animate=true)
include("biblio.jl")
using HorizonSideFix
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
            if isborder(r,side) && isborder(r,left(side))
                moven!(r,right(side),n)
                return false
            end
        end
        move!(r,side)
        moven!(r,right(side),n)
    end
    return true
end

function move_obhod!(r,side::NTuple{2,HorizonSide})
    if move_obhod!(r,side[1])
        if move_obhod!(r,side[2])
            return true
        else
            move_obhod!(r,inverse(side[1]))
        end
    end
    return false
end
function arrow!(r,side::Any)
    while move_obhod!(r,side)
        putmarker!(r)
    end
end
function moveback_obhod!(r,side)
    while ismarker(r) && move_obhod!(r,side)
    end
end
inverse(side::NTuple{2,HorizonSide})=(HorizonSide(mod(Int64(side[1])+2,4)),HorizonSide(mod(Int64(side[2])+2,4)))
function crossx(r)
    for side in ((Nord,West),(Nord,Ost),(Sud,Ost),(Sud,West))
        print(side,inverse(side))
        arrow!(r,side)
        moveback_obhod!(r,inverse(side))
    end
end
crossx(r)