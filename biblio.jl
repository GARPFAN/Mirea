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
#заливка строки
function move!!(r,side)
    putmarker!(r)
    while isborder(r,side)==false
        move!(r,side)
        putmarker!(r)
    end
end
#возврат на начало
function turnbase(r::Robot,x=Int,y=Int)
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

#движение до упора с выводом кол-ва шагов
function move_to_border(r,side,n::Int)
    n=0
    while !isborder(r,side)
        move!(r,side)
        n+=1
    end
    return n
end


#попытка подв подвинуться в сторону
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


#обход препятствия
function move_ninja!(r,side)
    n=1
    vbok=HorizonSide(mod(Int64(side)-1,4))
    try_move!(r,side)
    return true
    while isborder(r,side)
        moven!(r,vbok,n)
        n+=1
        if isborder(r,vbok)
            return false
            break
        end
        vbok=inverse(vbok)
        try_move!(r,side)
    end
end



