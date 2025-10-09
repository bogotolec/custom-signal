--!strict

export type CustomSignal<T...> = typeof(setmetatable({}, {})) & {
	_headConnection: CustomConnection<T...>?,
	_headOnceConnection: CustomConnection<T...>?,

	_tailConnection: CustomConnection<T...>?,
	_tailOnceConnection: CustomConnection<T...>?,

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
	_func: (T...) -> (),
	_signal: CustomSignal<T...>,
	_prevConnection: CustomConnection<T...>?,
	_nextConnection: CustomConnection<T...>?,

	Disconnect: (CustomConnection<T...>) -> boolean,
}

return {}
