using HorizonSideFix
import HorizonSideFix: temperature  # Явный импорт для работы в REPL
include("pr31.jl")

# Структура для робота с координатами и температурой
mutable struct RobotState
    robot
    x::Int
    y::Int
end

# Конструктор
RobotState(robot) = RobotState(robot, 0, 0)

# Методы для работы с RobotState
function HorizonSideFix.move!(state::RobotState, side::HorizonSide)
    if move!(state.robot, side)
        # Обновляем координаты при движении
        if side == Nord
            state.y += 1
        elseif side == Sud
            state.y -= 1
        elseif side == Ost
            state.x += 1
        elseif side == West
            state.x -= 1
        end
        return true
    end
    return false
end

HorizonSideFix.isborder(state::RobotState, side::HorizonSide) = isborder(state.robot, side)
HorizonSideFix.putmarker!(state::RobotState) = putmarker!(state.robot)
HorizonSideFix.ismarker(state::RobotState) = ismarker(state.robot)
HorizonSideFix.temperature(state::RobotState) = temperature(state.robot)

# Адаптация move_obhod! для RobotState - используем существующую логику и обновляем координаты
function move_obhod!(state::RobotState, side::HorizonSide)
    # Сохраняем текущие координаты
    old_x = state.x
    old_y = state.y
    
    # Вызываем move_obhod! для базового робота
    result = move_obhod!(state.robot, side)
    
    if result
        # Обновляем координаты после успешного движения
        if side == Nord
            state.y += 1
        elseif side == Sud
            state.y -= 1
        elseif side == Ost
            state.x += 1
        elseif side == West
            state.x -= 1
        end
    end
    
    return result
end

function go_to_southwest!(robot)
    while move_obhod!(robot, West)
    end
    while move_obhod!(robot, Sud)
    end
end

function go_to_start!(robot, start_x, start_y)
    go_to_southwest!(robot)
    for _ in 1:start_x
        move_obhod!(robot, Ost)
    end
    for _ in 1:start_y
        move_obhod!(robot, Nord)
    end
end

# Версия для обычного робота
function trace_all!(robot, action!::Function)
    start_x = 0
    start_y = 0
    while move_obhod!(robot, West)
        start_x += 1
    end
    while move_obhod!(robot, Sud)
        start_y += 1
    end
    
    direction = Ost
    
    while true
        action!(robot)
        moved = false
        while move_obhod!(robot, direction)
            action!(robot)
            moved = true
        end
        
        # Если не смогли сдвинуться и достигли границы - завершаем
        if !moved && isborder(robot, direction)
            break
        end
        
        # Пытаемся перейти на следующую строку вверх
        if !move_obhod!(robot, Nord)
            break
        end
        # Меняем направление движения по строке (змейкой)
        direction = inverse_side(direction)
    end
    # Возвращаемся в исходную позицию
    go_to_start!(robot, start_x, start_y)
end

# Версия для RobotState с отслеживанием координат
function trace_all!(state::RobotState, action!::Function)
    # Перемещаемся в юго-западный угол и сбрасываем координаты
    state.x = 0
    state.y = 0
    while move_obhod!(state.robot, West)
        state.x -= 1
    end
    while move_obhod!(state.robot, Sud)
        state.y -= 1
    end
    
    start_x = state.x
    start_y = state.y
    direction = Ost
    
    while true
        action!(state)  # Передаём state с координатами
        moved = false
        while move_obhod!(state.robot, direction)
            # Обновляем координаты вручную
            if direction == Ost
                state.x += 1
            elseif direction == West
                state.x -= 1
            end
            action!(state)
            moved = true
        end
        
        if !moved && isborder(state.robot, direction)
            break
        end
        
        if !move_obhod!(state.robot, Nord)
            break
        end
        state.y += 1
        direction = inverse_side(direction)
    end
    # Возвращаемся в исходную позицию
    go_to_start!(state.robot, start_x - state.x, start_y - state.y)
    state.x = start_x
    state.y = start_y
end

# 2.1. Расстановка маркеров на всем поле
function mark_all!(robot)
    trace_all!(robot, r -> putmarker!(r))
end

# 2.2. Расстановка маркеров в шахматном порядке
function mark_chess!(robot)
    state = RobotState(robot)
    
    function mark_chess_cell(s::RobotState)
        # Используем координаты из state
        # В шахматном порядке: маркер на клетке (x,y) если (x+y) четно
        if (s.x + s.y) % 2 == 0
            putmarker!(s)
        end
    end
    
    trace_all!(state, mark_chess_cell)
    # Ставим маркер в исходной позиции (как требуется)
    putmarker!(state)
end

# 2.3. Максимальная температура клеток поля
function max_temperature(robot)
    state = RobotState(robot)
    max_temp = Ref(-Inf)
    
    function update_max(s::RobotState)
        temp = temperature(s)
        if temp > max_temp[]
            max_temp[] = temp
        end
    end
    
    trace_all!(state, update_max)
    return max_temp[]
end

# 2.4. Средняя температура клеток с маркерами
function average_temperature_markers(robot)
    state = RobotState(robot)
    total_temp = Ref(0.0)
    count = Ref(0)
    
    function update_average(s::RobotState)
        if ismarker(s)
            total_temp[] += temperature(s)
            count[] += 1
        end
    end
    
    trace_all!(state, update_average)
    
    return count[] > 0 ? total_temp[] / count[] : 0.0
end

# 2.5. Расстановка маркеров в шахматном порядке клетками N × N
function mark_chess_NxN!(robot, N::Int)
    state = RobotState(robot)
    last_marker_x = 0
    last_marker_y = 0
    
    function mark_chess_block(s::RobotState)
        # Определяем номер блока по координатам
        block_x = s.x ÷ N
        block_y = s.y ÷ N
        
        # Маркер ставим только в левом нижнем углу блока
        if s.x % N == 0 && s.y % N == 0
            # Шахматный порядок блоков: маркер если (block_x + block_y) четно
            if (block_x + block_y) % 2 == 0
                putmarker!(s)
                last_marker_x = s.x
                last_marker_y = s.y
            end
        end
    end
    
    trace_all!(state, mark_chess_block)
    
    # Возвращаемся в левый нижний угол последней шахматной клетки с маркером
    go_to_southwest!(state.robot)
    # Двигаемся к последней позиции с маркером
    for _ in 1:last_marker_x
        move_obhod!(state.robot, Ost)
    end
    for _ in 1:last_marker_y
        move_obhod!(state.robot, Nord)
    end
end
# Функция-пустышка, которая ничего не делает
function skip(r)
    # ничего не делаем
end

r = Robot("32.sit", animate=true)
#mark_all!(r)
max_temperature(r)