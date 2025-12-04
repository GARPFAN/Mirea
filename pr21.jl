using HorizonSideFix
include("biblio.jl")
r=Robot("16.sit",animate=true)

#движение на заданное кол-во шагов
function moven!(r,side,n)
    for i in 1:n
        move!(r,side)
    end
end

#обход препятствия
function move_ninja!(r,side)
    function ninja_back!(r,side,n)
        if n%2==0
                u=n/2
                moven!(r,side,u)
        end
        if n%2==1
                u=(n ÷ 2) + 1
                moven!(r,side,u)
        end
    end
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    while isborder(r,side)
        moven!(r,vbok,n)
        if isborder(r,vbok)
            ninja_back!(r,inverse(vbok),n)
            return false
        end
        n+=1
        vbok=inverse(vbok)
    end
    if !isborder(r,side)
        move!(r,side)
        ninja_back!(r,vbok,n-1)
        return true
    end
end

function arrow!(r,side)
    while move_ninja!(r,side)
        putmarker!(r)
    end
end
function moveback_ninja!(r,side)
    while ismarker(r) && move_ninja!(r,side)
    end
end

inverse(side::HorizonSide)=HorizonSide(mod(Int64(side)+2,4))

function cross(r)
    for i in 0:3
        arrow!(r,HorizonSide(i))
        moveback_ninja!(r,inverse(HorizonSide(i)))
    end
end
cross(r)
#arrow!(r,Nord)
#moveback_ninja!(r,Sud)