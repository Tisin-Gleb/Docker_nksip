-module(user_handler).

-behaviour(cowboy_handler).

-export([init/2]).

init(Req0, State) ->
    Method = cowboy_req:method(Req0),
    handle_request(Method, Req0, State).

handle_request(<<"GET">>, Req0, State) ->
    %% Получаем ID из параметра пути
    Id = cowboy_req:binding(id, Req0),
    io:format("cowboy: Id = ~p~n", [Id]),
    case ets:lookup(clients, Id) of
    [{Id, Uri}] ->
        io:format("DEBUG: Found URI: ~p~n", [Uri]),
        sip_client:call(Uri),
        Response = jsx:encode(#{<<"status">> => <<"call_initiated">>}),
        Req = cowboy_req:reply(200,
            #{<<"content-type">> => <<"application/json">>},
            Response,
            Req0);
    [] ->
        io:format("DEBUG: No entry for ID ~p~n", [Id]),
        io:format("DEBUG: All ETS entries: ~p~n", [ets:tab2list(clients)]),

        Response = jsx:encode(#{<<"error">> => <<"client_not_found">>}),
        Req = cowboy_req:reply(404,
            #{<<"content-type">> => <<"application/json">>},
            Response,
            Req0)
    end,
    io:format("cowboy req:~p~n",[Req0]),
    {ok, Req, State};
handle_request(_, Req0, State) ->
    Req = cowboy_req:reply(405, #{
        <<"allow">> => <<"GET">>
    }, Req0),
    {ok, Req, State}.