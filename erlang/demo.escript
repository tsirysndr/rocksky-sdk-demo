#!/usr/bin/env escript
%%! -pa _build/default/lib/rocksky_erl/ebin -pa _build/default/lib/rocksky_demo/ebin
main(_) ->
    Actor = <<"did:plc:7vdlgi2bflelz7mmuxoqjfcr">>,

    %% Platform totals.
    {ok, S} = rocksky:global_stats(),
    io:format("global: ~p scrobbles · ~p users · ~p tracks~n",
              [maps:get(<<"scrobbles">>,S), maps:get(<<"users">>,S), maps:get(<<"tracks">>,S)]),

    %% Charts over a typed date window — this past week.
    io:format("~ntop tracks this week:~n", []),
    {ok, TT} = rocksky:top_tracks_interval(5, 0, {days, 7}),
    [io:format("  ~s - ~s~n", [maps:get(<<"artist">>,T,<<"?">>), maps:get(<<"title">>,T,<<"?">>)]) || T <- TT],

    %% The whole read-query catalog is reachable via get(Nsid, Params).
    {ok, #{<<"albums">> := Albums}} =
        rocksky:get(<<"app.rocksky.album.getAlbums">>, #{<<"limit">> => 3}),
    io:format("~nalbums:~n", []),
    [io:format("  ~s - ~s~n", [maps:get(<<"artist">>,A,<<"?">>), maps:get(<<"title">>,A,<<"?">>)]) || A <- Albums],
    case Albums of
        [#{<<"uri">> := Uri, <<"title">> := Title} | _] ->
            io:format("tracks on \"~s\":~n", [Title]),
            {ok, #{<<"tracks">> := Tracks}} =
                rocksky:get(<<"app.rocksky.album.getAlbumTracks">>, #{<<"uri">> => Uri}),
            [io:format("  ~p. ~s~n",
                       [maps:get(<<"trackNumber">>,Tk,0), maps:get(<<"title">>,Tk,<<"?">>)]) || Tk <- Tracks];
        _ -> ok
    end,

    %% Match a bare title + artist to full canonical metadata.
    {ok, MM} = rocksky:match_song(<<"Chaser">>, <<"Calibro 35">>),
    io:format("~nmatch \"Chaser\" / Calibro 35 -> ~s · ~pms · mbId ~s~n",
              [maps:get(<<"album">>, MM, <<"?">>), maps:get(<<"duration">>, MM, 0),
               maps:get(<<"mbId">>, MM, <<"?">>)]),

    %% An actor: profile + social graph.
    {ok, Profile} = rocksky:profile(Actor),
    {ok, #{<<"follows">> := Follows}} =
        rocksky:get(<<"app.rocksky.graph.getFollows">>, #{<<"actor">> => Actor, <<"limit">> => 100}),
    io:format("~nactor: ~s~n", [maps:get(<<"handle">>, Profile, Actor)]),
    io:format("  follows: ~p~n", [length(Follows)]),

    %% Identity hash — identical across every Rocksky SDK.
    io:format("~nsong hash: ~s~n",
              [rocksky:song_hash(<<"Chaser">>,<<"Calibro 35">>,<<"Jazzploitation">>)]).
