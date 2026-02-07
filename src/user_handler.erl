-module(user_handler).

-behaviour(cowboy_handler).

-export([init/2]).

init(Req0, State) ->
    Method = cowboy_req:method(Req0),
    handle_request(Method, Req0, State).

handle_request(<<"GET">>, Req0, State) ->
    Id = cowboy_req:binding(id, Req0),
    case ets:lookup(clients, Id) of
    [{Id, Uri}] ->
        sip_client:call(Uri),
        Response = jsx:encode(#{<<"status">> => <<"call_initiated">>}),
        Req = cowboy_req:reply(200,
            #{<<"content-type">> => <<"application/json">>},
            Response,
            Req0);
    [] ->
        Response = jsx:encode(#{<<"error">> => <<"client_not_found">>}),
        Req = cowboy_req:reply(404,
            #{<<"content-type">> => <<"application/json">>},
            Response,
            Req0)
    end,
    {ok, Req, State};
handle_request(_, Req0, State) ->
    Req = cowboy_req:reply(405, #{
        <<"allow">> => <<"GET">>
    }, Req0),
    {ok, Req, State}.