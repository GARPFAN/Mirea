using HorizonSideFix
r=Robot("25.sit", animate=true)
include("biblio.jl")

#обход препятствия
function move_ninja!(r,side)
    function ninja_back!(r,side,n)
        if n>1 && n%2==0
                u=n/2 - 1
                moven!(r,side,u)
        end
        if n>1 && n%2==1
                u=(n ÷ 2)
                moven!(r,side,u)
        end
        return u
    end
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    while isborder(r,side)
        moven!(r,vbok,n)
        n+=1
        if !isborder(r,side)
            move!(r,side)
            u = ninja_back!(r,inverse(vbok),n)
            return true, u
        elseif isborder(r,vbok)
            ninja_back!(r,inverse(vbok),n)
            return false, 0
        end
        vbok=inverse(vbok)
    end
end

function pr25!(r,side)
    if isborder(r,side)
        print(move_ninja!(r,side)[2])
    end
end
pr25!(r,Nord)
