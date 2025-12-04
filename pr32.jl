using HorizonSideFix
include("pr31.jl")

# Вспомогательная функция для перемещения в юго-западный угол
function go_to_southwest!(robot)
    while move_obhod!(robot, West)
    end
    while move_obhod!(robot, Sud)
    end
end

# Вспомогательная функция для перемещения в исходную позицию
function go_to_start!(robot, start_x, start_y)
    # Возвращаемся в левый нижний угол
    while move_obhod!(robot, West)
    end
    while move_obhod!(robot, Sud)
    end
    # Двигаемся в исходную позицию
    for _ in 1:start_x
        move_obhod!(robot, Ost)
    end
    for _ in 1:start_y
        move_obhod!(robot, Nord)
    end
end

# Обобщенная функция для прохода "змейкой" по всему полю
function trace_all!(robot, action!::Function)
    # Сохраняем начальную позицию
    start_x = 0
    start_y = 0
    while move_obhod!(robot, West)
        start_x += 1
    end
    while move_obhod!(robot, Sud)
        start_y += 1
    end
    
    # Перемещаемся в юго-западный угол
    go_to_southwest!(robot)
    
    # Начинаем движение "змейкой"
    direction = Ost  # Начинаем движение вправо
    
    while true
        # Выполняем действие в текущей клетке
        action!(robot)
        
        # Двигаемся по строке
        moved = false
        while move_obhod!(robot, direction)
            action!(robot)
            moved = true
        end
        
        # Если не смогли сдвинуться, значит достигли границы
        if !moved && isborder(robot, direction)
            break
        end
        
        # Поднимаемся на одну строку вверх
        if !move_obhod!(robot, Nord)
            break  # Достигли верхней границы
        end
        
        # Меняем направление
        direction = direction == Ost ? West : Ost
    end
    
    # Возвращаемся в исходную позицию
    go_to_start!(robot, start_x, start_y)
end

# 2.1. Расстановка маркеров на всем поле
function mark_all!(robot)
    trace_all!(robot) do r
        putmarker!(r)
    end
end

# 2.2. Расстановка маркеров в шахматном порядке
function mark_chess!(robot)
    # Сохраняем начальную позицию
    start_x = 0
    start_y = 0
    while move_obhod!(robot, West)
        start_x += 1
    end
    while move_obhod!(robot, Sud)
        start_y += 1
    end
    
    # Перемещаемся в юго-западный угол
    go_to_southwest!(robot)
    
    direction = Ost
    row = 0
    
    while true
        # В четных строках (0, 2, 4...) ставим маркер на четных позициях (0, 2, 4...)
        # В нечетных строках (1, 3, 5...) ставим маркер на нечетных позициях (1, 3, 5...)
        # Это дает шахматный порядок
        if row % 2 == 0
            putmarker!(robot)  # В четных строках начинаем с маркера
        end
        
        # Двигаемся по строке
        moved = false
        col = 1
        while move_obhod!(robot, direction)
            # Чередуем маркеры: в четных строках на четных позициях, в нечетных на нечетных
            if direction == Ost
                # Движение вправо
                if (row % 2 == 0 && col % 2 == 0) || (row % 2 == 1 && col % 2 == 1)
                    putmarker!(robot)
                end
            else
                # Движение влево - инвертируем логику
                if (row % 2 == 0 && col % 2 == 1) || (row % 2 == 1 && col % 2 == 0)
                    putmarker!(robot)
                end
            end
            col += 1
            moved = true
        end
        
        if !moved && isborder(robot, direction)
            break
        end
        
        if !move_obhod!(robot, Nord)
            break
        end
        row += 1
        direction = direction == Ost ? West : Ost
    end
    
    go_to_start!(robot, start_x, start_y)
    # Ставим маркер в исходной позиции (как требуется)
    putmarker!(robot)
end

# 2.3. Максимальная температура клеток поля
function max_temperature(robot)
    max_temp = -Inf
    trace_all!(robot) do r
        temp = temperature(r)
        if temp > max_temp
            max_temp = temp
        end
    end
    return max_temp
end

# 2.4. Средняя температура клеток с маркерами
function average_temperature_markers(robot)
    total_temp = 0.0
    count = 0
    
    trace_all!(robot) do r
        if ismarker(r)
            total_temp += temperature(r)
            count += 1
        end
    end
    
    return count > 0 ? total_temp / count : 0.0
end

# 2.5. Расстановка маркеров в шахматном порядке клетками N × N
function mark_chess_NxN!(robot, N::Int)
    # Сохраняем начальную позицию
    start_x = 0
    start_y = 0
    while move_obhod!(robot, West)
        start_x += 1
    end
    while move_obhod!(robot, Sud)
        start_y += 1
    end
    
    # Перемещаемся в юго-западный угол
    go_to_southwest!(robot)
    
    direction = Ost
    row = 0
    last_marker_x = 0
    last_marker_y = 0
    
    while true
        # Определяем номер блока по строке
        block_row = row ÷ N
        
        # Проверяем, находимся ли мы в левом нижнем углу блока (row % N == 0)
        if row % N == 0
            # Определяем номер блока по колонке (начинаем с 0)
            block_col = 0
            
            # Ставим маркер, если блок "черный" (шахматный порядок блоков)
            if (block_row % 2 == 0 && block_col % 2 == 0) || 
               (block_row % 2 == 1 && block_col % 2 == 1)
                putmarker!(robot)
                last_marker_x = 0
                last_marker_y = row
            end
        end
        
        # Двигаемся по строке
        moved = false
        col = 1
        
        while move_obhod!(robot, direction)
            # Определяем номер блока по колонке
            block_col = col ÷ N
            
            # Проверяем, находимся ли мы в левом нижнем углу блока
            if row % N == 0 && col % N == 0
                # Ставим маркер, если блок "черный"
                if (block_row % 2 == 0 && block_col % 2 == 0) || 
                   (block_row % 2 == 1 && block_col % 2 == 1)
                    putmarker!(robot)
                    if direction == Ost
                        last_marker_x = col
                        last_marker_y = row
                    end
                end
            end
            
            col += 1
            moved = true
        end
        
        if !moved && isborder(robot, direction)
            break
        end
        
        if !move_obhod!(robot, Nord)
            break
        end
        row += 1
        direction = direction == Ost ? West : Ost
    end
    
    # Возвращаемся в левый нижний угол последней шахматной клетки с маркером
    go_to_southwest!(robot)
    # Двигаемся к последней позиции с маркером
    for _ in 1:last_marker_x
        move_obhod!(robot, Ost)
    end
    for _ in 1:last_marker_y
        move_obhod!(robot, Nord)
    end
end

