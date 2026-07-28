#!/usr/bin/env escript
%%! -pa _build/default/lib/rocksky_erl/ebin -pa _build/default/lib/rocksky_demo/ebin
%% RemotePlayer — register a Rocksky-controllable device, advertise a track, and
%% print every command a controller sends (play/pause/next/previous/seek/enqueue).
%%
%%   rebar3 compile
%%   ROCKSKY_TOKEN=<jwt> ./remote_player.escript
main(_) ->
    Token = token(),

    %% Register as a controllable device — the name is the device-picker label.
    Player = rocksky_remote_player:connect(Token, <<"Demo Player">>),

    %% Print each incoming controller command as it arrives.
    rocksky_remote_player:spawn_listener(Player, fun(Cmd) ->
        io:format("command: ~p~n", [Cmd])
    end),

    %% Advertise what we're "playing".
    {ok, _} = rocksky_remote_player:set_now_playing(Player, #{
        <<"title">> => <<"Chaser">>,
        <<"artist">> => <<"Calibro 35">>,
        <<"album">> => <<"Jazzploitation">>,
        <<"albumArtist">> => <<"Calibro 35">>,
        <<"durationMs">> => 182320,
        <<"elapsedMs">> => 0,
        <<"isPlaying">> => true}),
    {ok, _} = rocksky_remote_player:set_status(Player, <<"playing">>),
    {ok, _} = rocksky_remote_player:set_queue(Player, [#{
        <<"title">> => <<"Chaser">>,
        <<"artist">> => <<"Calibro 35">>,
        <<"durationMs">> => 182320}], 0),

    io:format("player \"Demo Player\" is live — listening for commands (30s)...~n"),
    timer:sleep(30000),

    rocksky_remote_player:disconnect(Player),
    io:format("done~n").

token() ->
    case os:getenv("ROCKSKY_TOKEN") of
        false ->
            io:format("error: set ROCKSKY_TOKEN to a Rocksky access token~n"),
            halt(1);
        T -> list_to_binary(T)
    end.
