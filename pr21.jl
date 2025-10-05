using HorizonSideFix
include("biblio.jl")
r=Robot("16.sit",animate=true)

function bikinibottom_ninja(r::Robot)
    x=y=0
    while move_ninja!(r,West)
        x+=1
    end
    while move_ninja!(r,Sud)
        y+=1
    end
    return x,y
end

function turnbase_ninja(r::Robot,x=Int,y=Int)
    for i in range(1,x)
        move_ninja!(r,Ost)
    end
    for i in range(1,y)
        move_ninja!(r,Nord)
    end
end

function try_move!(r,side)
    if !isborder(r,side)
        move!(r,side)
        return true
    else return false
    end
end

#движение на заданное кол-во шагов
function moven!(r,side,n)
    for i in 1:n
        move!(r,side)
    end
end

function ninja_back!(r,side,n)
    if n>1 && n%2==0
            u=n/2 - 1
            moven!(r,side,u)
    end
    if n>1 && n%2==1
            u=(n ÷ 2)
            moven!(r,side,u)
    end
end
#обход препятствия
function move_ninja!(r,side)
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    while isborder(r,side)
        moven!(r,vbok,n)
        n+=1
        if isborder(r,vbok)
            ninja_back!(r,inverse(vbok),n)
            return false
        end
        vbok=inverse(vbok)
    end
    if !isborder(r,side)
        move!(r,side)
        ninja_back!(r,vbok,n)
        return true
    end
end

function arrow!(r,side)
    while move_ninja!(r,side)
        putmarker!(r)
    end
end
function moveback_ninja!(r,side)
    while ismarker(r)
        move_ninja!(r,side)
    end
end

inverse(side::HorizonSide)=HorizonSide(mod(Int64(side)+2,4))

function nazad_padla(r)
    x,y=bikinibottom_ninja(r)
    turnbase_ninja(r,x,y)
end
function cross(r)
    for i in 0:3
        arrow!(r,HorizonSide(i))
        moveback_ninja!(r,inverse(HorizonSide(i)))
    end
end
#cross(r)
arrow!(r,Nord)
moveback_ninja!(r,Sud)