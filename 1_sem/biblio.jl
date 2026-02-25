
function move_back_by_markers!(r, side)
    while ismarker(r)
        move!(r, side)
    end
end

#в левый нижний угол с выводом координат начальной точки
function bikinibottom(r::Robot)
    x=y=0
    while isborder(r,West)==false
        move!(r,West)
        x+=1
    end
    while isborder(r,Sud)==false
        move!(r,Sud)
        y+=1
    end
    return x,y
end
inverse(side::HorizonSide)=HorizonSide(mod(Int64(side)+2,4))

function left(side::HorizonSide)
    return HorizonSide(mod(Int64(side)+1,4))
end

function right(side::HorizonSide)
    return HorizonSide(mod(Int64(side)-1,4))
end

#движение на заданное кол-во шагов
function moven!(r,side,n)
    for i in 1:n
        move!(r,side)
    end
end

# попытка подвинуться в сторону
function try_move!(r,side)
    if !isborder(r,side)
        move!(r,side)
        return true
    else 
        return false
    end
end

#возврат на начало
function turnbase!(r::Robot,x=Int,y=Int)
    while isborder(r,West)==false
        move!(r,West)
    end
    while isborder(r,Sud)==false
        move!(r,Sud)
    end
    for i in range(1,x)
        move!(r,Ost)
    end
    for i in range(1,y)
        move!(r,Nord)
    end
end
#заливка поля
function bucket(r::Robot)
    while !isborder(r,Ost)
        if isborder(r,Nord)
            move!!(r,Sud)
            move!(r,Ost)
        else
            move!!(r,Nord)
            move!(r,Ost)
        end
    end
    if isborder(r,Nord)
        move!!(r,Sud)
    
    else
        move!!(r,Nord)
    end
end

#заливка строки
function move_to_border_paint!(r,side)
    putmarker!(r)
    while isborder(r,side)==false
        move!(r,side)
        putmarker!(r)
    end
end


#движение до упора с выводом кол-ва шагов
function move_to_border!(r,side,n::Int)
    n=0
    while !isborder(r,side)
        move!(r,side)
        n+=1
    end
    return n
end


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

#обход бесконечного препятствия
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
    end
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    while isborder(r,side)
        moven!(r,vbok,n)
        n+=1
        if !isborder(r,side)
            move!(r,side)
            ninja_back!(r,inverse(vbok),n)
            return true
        elseif isborder(r,vbok)
            ninja_back!(r,inverse(vbok),n)
            return false
        end
        vbok=inverse(vbok)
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

#разворачивает на 180 и возвращает новую сторону движения
function razvorot!(r,side)
    move!(r,left(side))
    return inverse(side)
end

function razvorot_right!(r,side)
    move!(r,right(side))
    return inverse(side)
end
