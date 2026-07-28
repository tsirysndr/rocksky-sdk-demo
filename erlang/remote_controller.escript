#!/usr/bin/env escript
%%! -pa _build/default/lib/rocksky_erl/ebin -pa _build/default/lib/rocksky_demo/ebin
%% RemoteController — a remote UI: observe the user's devices (device list,
%% now-playing, status, queue) and drive them. On the first device seen, make it
%% primary and pause it. If a "Demo Player" from ./remote_player.escript is
%% present it is preferred as the target, so the two demos pair up cleanly.
%%
%%   rebar3 compile
%%   ROCKSKY_TOKEN=<jwt> ./remote_controller.escript
main(_) ->
    Token = token(),

    %% Register as a controller (controllers are hidden from device lists).
    Ctl = rocksky_remote_controller:connect(Token, <<"Demo Controller">>),

    %% Print each event; forward it to the main process so we can drive a device.
    Self = self(),
    rocksky_remote_controller:spawn_listener(Ctl, fun(Event) ->
        print_event(Event),
        Self ! {event, Event}
    end),

    io:format("controller \"Demo Controller\" is live — waiting for a device...~n"),
    drive(Ctl),

    io:format("listening for 20s...~n"),
    timer:sleep(20000),

    rocksky_remote_controller:disconnect(Ctl),
    io:format("done~n").

%% Wait for the first device, then set_primary + pause it.
drive(Ctl) ->
    receive
        {event, Event} ->
            case pick_device(Event) of
                undefined -> drive(Ctl);
                {DeviceId, Name} ->
                    io:format("driving \"~s\" (~s): set_primary + pause~n", [Name, DeviceId]),
                    {ok, _} = rocksky_remote_controller:set_primary(Ctl, DeviceId),
                    {ok, _} = rocksky_remote_controller:pause(Ctl, DeviceId)
            end
    after 15000 ->
        io:format("no devices seen — start ./remote_player.escript in another shell~n")
    end.

%% Pick a target from a `devices` snapshot or a `device_registered` event.
%% Prefer a device named "Demo Player" (our paired remote_player.escript), else
%% fall back to the first device in the snapshot.
pick_device(#{<<"type">> := <<"devices">>, <<"devices">> := Devices}) when Devices =/= [] ->
    Demo = [D || D <- Devices, maps:get(<<"name">>, D, <<>>) =:= <<"Demo Player">>],
    Chosen = case Demo of [D | _] -> D; [] -> hd(Devices) end,
    {maps:get(<<"deviceId">>, Chosen), maps:get(<<"name">>, Chosen, <<"?">>)};
pick_device(#{<<"type">> := <<"device_registered">>, <<"deviceId">> := Id} = E) ->
    {Id, maps:get(<<"clientName">>, E, <<"?">>)};
pick_device(_) ->
    undefined.

%% Pretty-print the events a controller receives.
print_event(#{<<"type">> := <<"devices">>, <<"devices">> := Devices}) ->
    Names = [maps:get(<<"name">>, D, <<"?">>) || D <- Devices],
    io:format("devices: ~p~n", [Names]);
print_event(#{<<"type">> := <<"now_playing">>, <<"track">> := T} = E) ->
    io:format("now_playing @ ~s: ~s - ~s~n",
              [maps:get(<<"deviceName">>, E, <<"?">>),
               maps:get(<<"artist">>, T, <<"?">>), maps:get(<<"title">>, T, <<"?">>)]);
print_event(#{<<"type">> := <<"status">>, <<"status">> := S} = E) ->
    io:format("status @ ~s: ~s~n", [maps:get(<<"deviceName">>, E, <<"?">>), S]);
print_event(#{<<"type">> := Type}) ->
    io:format("event: ~s~n", [Type]);
print_event(Other) ->
    io:format("event: ~p~n", [Other]).

token() ->
    case os:getenv("ROCKSKY_TOKEN") of
        false ->
            io:format("error: set ROCKSKY_TOKEN to a Rocksky access token~n"),
            halt(1);
        T -> list_to_binary(T)
    end.
