# Инструкция по использованию в Julia REPL

## Проблема с temperature в REPL

Если вы получаете ошибку `MethodError: no method matching temperature(::Robot)` при работе в REPL, следуйте этим инструкциям:

## Решение 1: Перезагрузите модуль

В REPL выполните:

```julia
using HorizonSideFix
include("pr31.jl")
include("pr32.jl")
```

Если ошибка все еще возникает, попробуйте:

## Решение 2: Перезагрузите Julia

Закройте и откройте REPL заново, затем выполните:

```julia
using HorizonSideFix
include("pr31.jl")
include("pr32.jl")
```

## Решение 3: Используйте Revise.jl

Установите Revise:
```julia
using Pkg
Pkg.add("Revise")
```

Затем в начале сессии:
```julia
using Revise
using HorizonSideFix
include("pr31.jl")
includet("pr32.jl")  # includet вместо include для автообновления
```

## Текущее состояние кода

Файл `pr32.jl` содержит:
- Строка 2: `import HorizonSideFix: temperature` - явный импорт
- Строка 36: `HorizonSideFix.temperature(state::RobotState) = temperature(state.robot)` - определение метода

Это должно работать как в скрипте, так и в REPL.

