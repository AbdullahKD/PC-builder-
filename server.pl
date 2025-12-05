:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/json_convert)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_cors)).
:- use_module(library(http/http_files)).

:- consult('pc_builder_clean.pl').

% Serve static files (index.html) from current directory
:- http_handler(root(.), http_reply_from_files('.', []), [prefix]).

% Enable CORS so the HTML page can talk to the Prolog backend
:- set_setting(http:cors, [*]).

:- http_handler(root(analyze), analyze_handler, [method(post), cors(*)]).

% Start the web server on port 8080
start_server(Port) :-
    http_server(http_dispatch, [port(Port)]).

% -----------------------
%   /analyze endpoint
% -----------------------

analyze_handler(Request) :-
    cors_enable(Request, [methods([post, get, options])]),
    catch(
        (
            http_read_json_dict(Request, DataIn),
            % Convert input strings to atoms to match Knowledge Base
            atom_string(CPU, DataIn.cpu),
            atom_string(GPU, DataIn.gpu),
            atom_string(MB, DataIn.motherboard),
            atom_string(RAM, DataIn.ram),
            atom_string(PSU, DataIn.psu),
            atom_string(Resolution, DataIn.resolution),
            
            % Perform calculations
            bottleneck_percent(CPU, GPU, Resolution, BottleneckPct),
            Score is round(100 - BottleneckPct),
            build_compatibility(CPU, MB, Compatibility),
            collect_recommendations(CPU, GPU, RAM, PSU, Resolution, Recs),
            collect_bottlenecks(CPU, GPU, Resolution, BottleneckPct, Bottlenecks),
            determine_status(BottleneckPct, Status),
            
            % Prepare JSON response
            Response = json([
                score=Score,
                bottleneck_percent=BottleneckPct,
                status=Status,
                compatibility=Compatibility,
                bottlenecks=Bottlenecks,
                recommendations=Recs
            ]),
            reply_json(Response)
        ),
        Error,
        (
            format('Content-type: application/json~n~n'),
            format('{\"error\": \"~w\"}~n', [Error])
        )
    ).

% ---------- Helpers for JSON assembly ----------

build_compatibility(CPU, MB, [json([
    issue="CPU-Motherboard",
    status=Status,
    detail=Detail
])]) :-
    cpu(CPU, Brand, _),
    motherboard(MB, Socket, _),
    ( ((Brand == intel, Socket == lga1700) ; (Brand == amd, Socket == am5)) ->
      Status = "OK",
      Detail = "CPU and motherboard socket are compatible."
    ; Status = "Mismatch",
      Detail = "CPU socket does not match motherboard socket."
    ).

collect_recommendations(CPU, GPU, RAM, PSU, Resolution, Recommendations) :-
    findall(R, make_recommendation(CPU, GPU, RAM, PSU, Resolution, R), Recommendations).

make_recommendation(CPU, GPU, _RAM, _PSU, Resolution, json([
    type="System",
    priority="High",
    suggestion=Suggestion
])) :-
    bottleneck_percent(CPU, GPU, Resolution, Pct),
    Pct > 20,
    format(string(Suggestion), "Upgrade suggested to balance performance (bottleneck ~1f%%).", [Pct]).

make_recommendation(_, _, RAM, _, _, json([
    type="Memory",
    priority="Medium",
    suggestion="Consider upgrading to faster DDR5 (≥6000 MHz) for better multitasking."
])) :-
    ram(RAM, _, Speed),
    Speed < 6000.

make_recommendation(_, GPU, _, PSU, _, json([
    type="Power Supply",
    priority="Medium",
    suggestion="Upgrade PSU if total GPU and CPU power draw exceeds current wattage."
])) :-
    psu(PSU, W),
    gpu(GPU, _, _, VRAM),
    Required is 500 + VRAM*15,
    W < Required.

make_recommendation(_, _, _, _, _, json([
    type="General",
    priority="Low",
    suggestion="Your system configuration looks solid; no immediate upgrades required."
])).

% Determine overall status based on bottleneck percentage
determine_status(Pct, "good") :- Pct < 10, !.
determine_status(Pct, "warning") :- Pct < 20, !.
determine_status(_, "error").

% Collect bottleneck information
collect_bottlenecks(CPU, GPU, _Resolution, Pct, Bottlenecks) :-
    ( Pct > 15 ->
        cpu(CPU, _, CpuScore),
        gpu(GPU, _, GpuScore, _),
        ( CpuScore < GpuScore ->
            Bottlenecks = [json([
                component="CPU",
                severity="Medium",
                detail="CPU may limit GPU performance at this resolution. Consider upgrading."
            ])]
        ; Bottlenecks = [json([
                component="GPU",
                severity="Medium",
                detail="GPU may limit overall performance. Consider upgrading for better frame rates."
            ])]
        )
    ; Bottlenecks = []
    ).
