--!strict

export type CustomSignal<T...> = typeof(setmetatable({}, {})) & {
	_connections: { (T...) -> () },
	_onceConnections: { (T...) -> () },
	_onceCnt: number,

	_storedEvents: { typeof(table.pack(...)) },
	_storePopIndex: number,
	_storePushIndex: number,

	Connect: (CustomSignal<T...>, (T...) -> ()) -> number,
	_Disconnect: (CustomSignal<T...>, index: number) -> boolean,

	Once: (CustomSignal<T...>, (T...) -> ()) -> number,
	_DisconnectOnce: (CustomSignal<T...>, index: number) -> boolean,

	Fire: (CustomSignal<T...>, T...) -> (),
}

export type CustomConnection<T...> = typeof(setmetatable({}, {})) & {
	_signal: CustomSignal<T...>,
	_index: number,

	Disconnect: (CustomConnection<T...>) -> boolean,
}

return {}
