
% PC BUILD ADVISOR 


% KNOWLEDGE BASE

% CPU(Name, Brand, TierScore)
cpu('Intel Core i9-14900K', intel, 98).
cpu('Intel Core i7-14700K', intel, 93).
cpu('Intel Core i5-14600K', intel, 88).
cpu('AMD Ryzen 9 9950X3D', amd, 99).
cpu('AMD Ryzen 7 9700X', amd, 91).
cpu('AMD Ryzen 5 9600X', amd, 86).
cpu('AMD Ryzen 5 9500F', amd, 80).

% GPU(Name, Brand, TierScore, VRAM)
gpu('NVIDIA RTX 5090', nvidia, 100, 24).
gpu('NVIDIA RTX 5080', nvidia, 95, 16).
gpu('NVIDIA RTX 5070', nvidia, 90, 12).
gpu('NVIDIA RTX 5060', nvidia, 82, 8).
gpu('NVIDIA RTX 4090', nvidia, 98, 24).
gpu('NVIDIA RTX 4080 Super', nvidia, 94, 16).
gpu('NVIDIA RTX 4070 Ti Super', nvidia, 91, 16).
gpu('NVIDIA RTX 4070', nvidia, 88, 12).

% Motherboard(Name, Socket, FormFactor)
motherboard('ASUS Z790 HERO', lga1700, atx).
motherboard('MSI B650 TOMAHAWK', am5, atx).
motherboard('ASUS B760 PLUS', lga1700, micro_atx).
motherboard('Gigabyte X670 AORUS', am5, atx).

% RAM(Name, Type, SpeedMHz)
ram('Corsair Vengeance 32GB DDR5', ddr5, 6000).
ram('G.Skill Trident Z5 32GB DDR5', ddr5, 6400).
ram('Kingston Fury Beast 16GB DDR5', ddr5, 5600).

% PSU(Name, Wattage)
psu('Corsair RM850x', 850).
psu('Seasonic Focus GX-750', 750).
psu('Cooler Master MWE 650', 650).

% Better component relationships (for recommendations)
better_gpu('NVIDIA RTX 5070', 'NVIDIA RTX 5080').
better_gpu('NVIDIA RTX 5080', 'NVIDIA RTX 5090').
better_gpu('AMD RX 8700 XT', 'AMD RX 8800 XT').
better_gpu('AMD RX 8800 XT', 'AMD RX 8900 XTX').

better_cpu('Intel Core i5-14600K', 'Intel Core i7-14700K').
better_cpu('Intel Core i7-14700K', 'Intel Core i9-14900K').
better_cpu('AMD Ryzen 5 9600X', 'AMD Ryzen 7 9700X').
better_cpu('AMD Ryzen 7 9700X', 'AMD Ryzen 9 9950X3D').

better_psu('Cooler Master MWE 650', 'Seasonic Focus GX-750').
better_psu('Seasonic Focus GX-750', 'Corsair RM850x').

better_ram('Kingston Fury Beast 16GB DDR5', 'Corsair Vengeance 32GB DDR5').
better_ram('Corsair Vengeance 32GB DDR5', 'G.Skill Trident Z5 32GB DDR5').

% BOTTLENECK & RECOMMENDATION LOGIC

% Calculate bottleneck percentage between CPU and GPU
bottleneck_percent(CPU, GPU, Resolution, Percent) :-
    cpu(CPU, _, CpuScore),
    gpu(GPU, _, GpuScore, _),
    resolution_weight(Resolution, CpuW, GpuW),
    WeightedCpu is CpuScore * CpuW,
    WeightedGpu is GpuScore * GpuW,
    Diff is abs(WeightedCpu - WeightedGpu),
    Max is max(WeightedCpu, WeightedGpu),
    Percent is Diff * 100 / Max.

% Weight factors by resolution
resolution_weight('1080p', 1.2, 0.8).  % CPU bound
resolution_weight('1440p', 1.0, 1.0).  % Balanced
resolution_weight('4K', 0.8, 1.2).     % GPU bound

% SYSTEM RECOMMENDATIONS

system_recommendations(CPU, GPU, RAM, PSU, Resolution) :-
    bottleneck_percent(CPU, GPU, Resolution, Pct),
    format('Bottleneck Estimate: ~1f%%~n', [Pct]),
    recommend_cpu_gpu(CPU, GPU, Pct, Resolution),
    recommend_ram(RAM),
    recommend_psu(PSU, GPU).

% CPU/GPU recommendation logic
recommend_cpu_gpu(CPU, GPU, Pct, Resolution) :-
    ( Pct < 10 ->
        writeln('CPU and GPU are well balanced for the chosen resolution.')
    ; Pct < 20 ->
        writeln('Minor performance imbalance detected; system will still perform well.')
    ; resolution_weight(Resolution, CpuW, GpuW),
      ( CpuW > GpuW ->
            ( better_cpu(CPU, Better), format('Consider upgrading CPU to ~w for improved balance.~n', [Better]))
      ; better_gpu(GPU, Better), format('Consider upgrading GPU to ~w for improved balance.~n', [Better]))
    ).

% RAM recommendation
recommend_ram(RAM) :-
    ram(RAM, _, Speed),
    ( Speed < 6000 ->
        better_ram(RAM, Better),
        format('Your RAM speed is moderate. Consider upgrading to ~w for better performance.~n', [Better])
    ; writeln('RAM speed is optimal for modern CPUs.')
    ).

% PSU recommendation
recommend_psu(PSU, GPU) :-
    psu(PSU, Wattage),
    gpu(GPU, _, _, VRAM),
    Required is 500 + (VRAM * 15),
    ( Wattage < Required ->
        better_psu(PSU, Better),
        format('Your PSU might be underpowered. Consider upgrading to ~w.~n', [Better])
    ; writeln('PSU wattage is sufficient for the selected GPU.')
    ).

% COMPATIBILITY CHECK

check_compatibility(CPU, MB) :-
    ( cpu(CPU, Brand, _),
      motherboard(MB, Socket, _) ->
        ( (Brand == intel, member(Socket, [lga1700])) ->
            writeln('CPU and motherboard are compatible.')
        ; (Brand == amd, member(Socket, [am5])) ->
            writeln('CPU and motherboard are compatible.')
        ; writeln('CPU and motherboard socket mismatch.')
        )
    ; writeln('Could not verify compatibility.')
    ).

% USER INTERACTION 

start_advisor :-
    writeln('PC Build Advisor (2025 Edition)'),
    choose_cpu(CPU),
    choose_gpu(GPU),
    choose_motherboard(MB),
    choose_ram(RAM),
    choose_psu(PSU),
    choose_resolution(Resolution),
    writeln('-------------------------------------------'),
    format('Selected build:~nCPU: ~w~nGPU: ~w~nMotherboard: ~w~nRAM: ~w~nPSU: ~w~nResolution: ~w~n~n',
           [CPU, GPU, MB, RAM, PSU, Resolution]),
    check_compatibility(CPU, MB),
    writeln('-------------------------------------------'),
    system_recommendations(CPU, GPU, RAM, PSU, Resolution),
    writeln('-------------------------------------------'),
    writeln('Analysis complete.').

choose_cpu(CPU) :-
    writeln('Choose CPU:'),
    forall(cpu(Name,_,_), format('- ~w~n', [Name])),
    read(CPU).

choose_gpu(GPU) :-
    writeln('Choose GPU:'),
    forall(gpu(Name,_,_,_), format('- ~w~n', [Name])),
    read(GPU).

choose_motherboard(MB) :-
    writeln('Choose Motherboard:'),
    forall(motherboard(Name,_,_), format('- ~w~n', [Name])),
    read(MB).

choose_ram(RAM) :-
    writeln('Choose RAM:'),
    forall(ram(Name,_,_), format('- ~w~n', [Name])),
    read(RAM).

choose_psu(PSU) :-
    writeln('Choose PSU:'),
    forall(psu(Name,_), format('- ~w~n', [Name])),
    read(PSU).

choose_resolution(Resolution) :-
    writeln('Choose target resolution (type one of the following with quotes and a period):'),
    writeln("'1080p'.  '1440p'.  '4K'."),
    read(Resolution).
