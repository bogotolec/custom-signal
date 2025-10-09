--!strict

export type PublicCustomSignal<T...> = typeof(setmetatable({}, {})) & {
	Connect: (PublicCustomSignal<T...>, (T...) -> ()) -> PublicCustomConnection<T...>,
	Once: (PublicCustomSignal<T...>, (T...) -> ()) -> PublicCustomConnection<T...>,
	Fire: (PublicCustomSignal<T...>, T...) -> (),
}

export type PrivateCustomSignal<T...> = PublicCustomSignal<T...> & {
	_headConnection: PrivateCustomConnection<T...>?,
	_headOnceConnection: PrivateCustomConnection<T...>?,

	_tailConnection: PrivateCustomConnection<T...>?,
	_tailOnceConnection: PrivateCustomConnection<T...>?,

	_storedEvents: { typeof(table.pack(...)) },
	_storePopIndex: number,
	_storePushIndex: number,
}

export type PublicCustomConnection<T...> = typeof(setmetatable({}, {})) & {
	Disconnect: (PublicCustomConnection<T...>) -> boolean,
}

export type PrivateCustomConnection<T...> = PublicCustomConnection<T...> & {
	_func: (T...) -> (),
	_signal: PrivateCustomSignal<T...>,
	_prevConnection: PrivateCustomConnection<T...>?,
	_nextConnection: PrivateCustomConnection<T...>?,
}

return {}
