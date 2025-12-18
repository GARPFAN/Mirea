using HorizonSideFix
import HorizonSideFix: temperature


# Дойти в юго‑западный угол (левый нижний)
function go_to_southwest!(robot)
    while !isborder(robot, West)
        move!(robot, West)
    end
    while !isborder(robot, Sud)
        move!(robot, Sud)
    end
end

# Дойти в исходную клетку, зная смещения по x,y от юго‑западного угла
function go_to_start!(robot, start_x, start_y)
    go_to_southwest!(robot)
    for _ in 1:start_x
        move!(robot, Ost)
    end
    for _ in 1:start_y
        move!(robot, Nord)
    end
end

inverse_side(side::HorizonSide) = side == Ost ? West :
                                  side == West ? Ost  :
                                  side == Nord ? Sud  : Nord

# Обход всего поля «змейкой» из юго‑западного угла с возвратом робота
function trace_all!(robot, action!::Function)
    start_x = 0
    start_y = 0
    # смещения исходной клетки относительно юго‑западного угла
    while !isborder(robot, West)
        move!(robot, West)
        start_x += 1
    end
    while !isborder(robot, Sud)
        move!(robot, Sud)
        start_y += 1
    end

    direction = Ost
    finished  = false

    while !finished
        action!(robot)
        # идём по текущей строке
        while !isborder(robot, direction)
            move!(robot, direction)
            action!(robot)
        end
        # проверяем, есть ли строка выше
        if isborder(robot, Nord)
            finished = true
        else
            move!(robot, Nord)
            direction = inverse_side(direction)
        end
    end

    go_to_start!(robot, start_x, start_y)
end

#---------------- 2.1. Маркеры на всём поле ----------------#

function mark_all!(robot)
    trace_all!(robot, r -> putmarker!(r))
end

#---------------- 2.2. Шахматный порядок ----------------#

# Для шахматного порядка координаты можно не хранить явно:
# первая строка: ставим через одну, со второй начинаем с противоположной клетки.
function mark_chess!(robot)
    start_x = 0
    start_y = 0
    # найдём юго‑западный угол и запомним исходную позицию
    while !isborder(robot, West)
        move!(robot, West); start_x += 1
    end
    while !isborder(robot, Sud)
        move!(robot, Sud); start_y += 1
    end

    direction = Ost
    put = true  # ставить ли маркер в первой клетке строки

    finished = false
    while !finished
        if put
            putmarker!(robot)
        end
        # дальше через одну клетку
        while !isborder(robot, direction)
            move!(robot, direction)
            put = !put
            if put
                putmarker!(robot)
            end
        end
        # переход на следующую строку
        if isborder(robot, Nord)
            finished = true
        else
            move!(robot, Nord)
            put = !put           # смещение рисунка на одну клетку
            direction = inverse_side(direction)
        end
    end

    # в исходной клетке маркер должен стоять
    go_to_start!(robot, start_x, start_y)
    putmarker!(robot)
end

#---------------- 2.3. Максимальная температура ----------------#

function max_temperature(robot)
    max_t = -Inf
    trace_all!(robot) do r
        t = temperature(r)
        if t > max_t
            max_t = t
        end
    end
    return max_t
end

#---------------- 2.4. Средняя температура по клеткам с маркерами ----------------#

function average_temperature_markers(robot)
    s = 0.0
    k = 0
    trace_all!(robot) do r
        if ismarker(r)
            s += temperature(r)
            k += 1
        end
    end
    return k == 0 ? 0.0 : s / k
end

#---------------- 2.5. Шахматные блоки N×N ----------------#

function mark_chess_NxN!(robot, N::Int)
    # будем нумеровать блоки по ходу «змейки» и ставить маркер
    # в левом нижнем углу каждого блока, если номер блока чётный
    start_x = 0
    start_y = 0
    while !isborder(robot, West)
        move!(robot, West); start_x += 1
    end
    while !isborder(robot, Sud)
        move!(robot, Sud); start_y += 1
    end

    direction = Ost
    block_row = 0
    last_marker_block_x = 0
    last_marker_block_y = 0

    finished = false
    while !finished
        # в начале строки стоим в левом блоке block_x = 0
        block_x = 0
        # внизу строки, значит это левый нижний угол блока
        if (block_x + block_row) % 2 == 0
            putmarker!(robot)
            last_marker_block_x = block_x
            last_marker_block_y = block_row
        end
        # продвигаемся по строке по N клеток
        while !isborder(robot, direction)
            for _ in 1:N
                if isborder(robot, direction)
                    break
                end
                move!(robot, direction)
            end
            if isborder(robot, direction)
                break
            end
            block_x += 1
            if (block_x + block_row) % 2 == 0
                putmarker!(robot)
                last_marker_block_x = block_x
                last_marker_block_y = block_row
            end
        end
    end
end
r = Robot("no_bord.sit", animate=true)
average_temperature_markers(r)