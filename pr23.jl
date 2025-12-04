using HorizonSideFix
r=Robot("16.sit",animate=true)

# движение на заданное кол-во шагов
function moven!(r,side,n)
    for i in 1:n
        move!(r,side)
    end
end

#обход препятствия
function move_ninja!(r,side)
    function ninja_back!(r,side,n)
        if iseven(n)
                u=n/2
                moven!(r,side,u)
        end
        if isodd(n)
                u=(n ÷ 2) + 1
                moven!(r,side,u)
        end
    end
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    while isborder(r,side)
        if isborder(r,vbok)
            return false
        end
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

function move_ninja!(r,s::NTuple{2,HorizonSide})
    if move_ninja!(r,s[1])
        return true
        if move_ninja!(r,s[2])
            return true
        else
            move_ninja!(r,inverse(s[2]))
            movee_ninja!(r,inverse(s[1]))
            break
        end
    end
    return false
end


function move!x(r,side)
    x=y=0
    vbok=HorizonSide(mod(Int64(side)+1,4))
    while move_ninja!(r,(side,vbok))
        x+=1
        y+=1
        putmarker!(r)
    end
    return x,y
end
function movebackx(r,x,y,side)
    for i in 1:x
        move_ninja!(r,HorizonSide(mod(Int64(side)+2,4)))
    end
    for i in 1:y
        move_ninja!(r,HorizonSide(mod(Int64(side)+3,4)))
    end
end
inverse(side::HorizonSide)=HorizonSide(mod(Int64(side)+2,4))
function crossx(r)
    for i in 0:3
        x,y=move!x(r,HorizonSide(i))
        movebackx(r,x,y,HorizonSide(i))
    end
end
#crossx(r)
x,y=move!x(r,Nord)
movebackx(r,x,y,Nord)
print(x,y)

