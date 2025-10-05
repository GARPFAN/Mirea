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

# движение на заданное кол-во шагов
function moven!(r,side,n)
    for i in 1:n
        move!(r,side)
    end
end

# обход препятствия
function move_ninja!(r,side)
    n = 0
    step = 1
    original_side = side
    
    while isborder(r,side)
        # Пробуем обойти препятствие
        vbok = HorizonSide(mod(Int(side) + 1, 4))  # перпендикулярное направление
        
        # Двигаемся вбок
        for i in 1:step
            if isborder(r,vbok)
                # Не можем обойти - возвращаемся
                moven!(r, inverse(vbok), i-1)
                return false
            end
            move!(r,vbok)
        end
        
        # Пробуем двигаться вперед
        if !isborder(r,side)
            move!(r,side)
            # Возвращаемся к исходной линии
            moven!(r, inverse(vbok), step)
            return true
        else
            # Увеличиваем шаг для следующей попытки
            step += 1
        end
    end
    
    # Если нет препятствия - просто двигаемся
    if !isborder(r,side)
        move!(r,side)
        return true
    end
    
    return false
end

function arrow!(r,side)
    putmarker!(r)  # ставим маркер в центре
    
    while move_ninja!(r,side)
        putmarker!(r)
    end
end

function moveback!(r,side)
    while try_move!(r,side)
        # Просто двигаемся назад без маркеров
    end
end

inverse(side::HorizonSide) = HorizonSide(mod(Int(side) + 2, 4))

function cross(r)
    putmarker!(r)  # центральная клетка
    
    for i in 0:3
        side = HorizonSide(i)
        arrow!(r, side)
        moveback!(r, inverse(side))
    end
end

cross(r)