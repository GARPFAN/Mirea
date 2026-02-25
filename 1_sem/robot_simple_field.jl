using HorizonSideFix
import HorizonSideFix: temperature
# include("pr31.jl") # Если нужна дополнительная функциональность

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

# ==================== БЕЗ ПЕРЕГОРОДОК ====================

function go_to_southwest!(robot)
    """Перемещает робота в юго-западный угол поля"""
    while !isborder(robot, west)
        move!(robot, West)
    end
    while !isborder(r,sud)
        move!(robot, Sud)
    end
end

function go_to_position!(robot, start_x, start_y)
    """Перемещает робота на позицию (start_x, start_y) от юго-западного угла"""
    for _ in 1:start_x
        move!(robot, Ost)
    end
    for _ in 1:start_y
        move!(robot, Nord)
    end
end

# Обход всего поля змейкой
function trace_all!(robot, action!::Function)
    """Обходит все поле слева направо и справа налево (змейка), выполняя action! на каждой клетке"""
    start_x = 0
    start_y = 0
    
    # Идем в юго-западный угол
    go_to_southwest!(robot)
    
    direction = Ost
    
    while true
        action!(robot)
        moved = false
        
        # Движемся в текущем направлении (вправо или влево)
        while move!(robot, direction)
            action!(robot)
            moved = true
        end
        
        # Если не смогли сдвинуться, пытаемся вверх
        if !move!(robot, Nord)
            break
        end
        
        # Меняем направление (змейка)
        direction = inverse_side(direction)
    end
end

# Версия для RobotState с отслеживанием координат
function trace_all!(state::RobotState, action!::Function)
    """Обходит все поле со отслеживанием координат (x, y)"""
    # Перемещаемся в юго-западный угол
    state.x = 0
    state.y = 0
    go_to_southwest!(state.robot)
    
    start_x = state.x
    start_y = state.y
    direction = Ost
    
    while true
        action!(state)
        moved = false
        
        # Движемся в текущем направлении
        while move!(state.robot, direction)
            # Обновляем координаты
            if direction == Ost
                state.x += 1
            elseif direction == West
                state.x -= 1
            end
            action!(state)
            moved = true
        end
        
        # Если не смогли сдвинуться, пытаемся вверх
        if !move!(state.robot, Nord)
            break
        end
        state.y += 1
        
        # Меняем направление (змейка)
        direction = inverse_side(direction)
    end
end

# ==================== ЗАДАНИЯ ====================

# 2.1. Расстановка маркеров на всем поле
function mark_all!(robot)
    """Ставит маркеры на всех клетках поля"""
    trace_all!(robot, r -> putmarker!(r))
end

# 2.2. Расстановка маркеров в шахматном порядке
function mark_chess!(robot)
    """Ставит маркеры в шахматном порядке
    Маркер ставится если (x + y) четно"""
    state = RobotState(robot)
    
    function mark_chess_cell(s::RobotState)
        if (s.x + s.y) % 2 == 0
            putmarker!(s)
        end
    end
    
    trace_all!(state, mark_chess_cell)
end

# 2.3. Максимальная температура клеток поля
function max_temperature(robot)
    """Находит максимальную температуру на поле"""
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
    """Вычисляет среднюю температуру клеток, на которых уже стоят маркеры"""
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

# 2.5. Расстановка маркеров в шахматном порядке блоками N × N
function mark_chess_NxN!(robot, N::Int)
    """Ставит маркеры в шахматном порядке блоками N×N
    Маркер ставится в левом нижнем углу блока, если (block_x + block_y) четно"""
    state = RobotState(robot)
    last_marker_x = 0
    last_marker_y = 0
    
    function mark_chess_block(s::RobotState)
        # Определяем номер блока по координатам
        block_x = s.x ÷ N
        block_y = s.y ÷ N
        
        # Маркер ставим только в левом нижнем углу блока
        if s.x % N == 0 && s.y % N == 0
            if (block_x + block_y) % 2 == 0
                putmarker!(s)
                last_marker_x = s.x
                last_marker_y = s.y
            end
        end
    end
    
    trace_all!(state, mark_chess_block)
    
    # Возвращаемся в юго-западный угол и затем к последней позиции с маркером
    go_to_southwest!(state.robot)
    go_to_position!(state.robot, last_marker_x, last_marker_y)
end

# ==================== ТЕСТИРОВАНИЕ ====================

r = Robot("no_bord.sit", animate=true)
mark_all!(r)
# max_temp = max_temperature(r)
# println("Максимальная температура: $max_temp")
# mark_chess!(r)
# avg_temp = average_temperature_markers(r)
# println("Средняя температура на маркерах: $avg_temp")
# mark_chess_NxN!(r, 3)
