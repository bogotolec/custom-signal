--!strict

local Types = require(script.Parent.CustomSignalTypes)

export type CustomConnection<T...> = Types.CustomConnection<T...>

local CustomConnection = {}
CustomConnection.__index = CustomConnection

function CustomConnection.new<T...>(
	signal: Types.CustomSignal<T...>,
	index: number,
	isOnce: boolean
): CustomConnection<T...>
	local self = {
		_signal = signal,
		_index = index,
		_isOnce = isOnce,
	}

	local connection = setmetatable(self :: any, CustomConnection)

	return connection
end

function CustomConnection:Disconnect<T...>(): boolean
	if self._signal and self._index then
		local signal: Types.CustomSignal<T...> = self._signal
		local index = self._index

		self._signal = nil :: any
		self._index = nil :: any

		if self._isOnce then
			return signal:_DisconnectOnce(index)
		else
			return signal:_Disconnect(index)
		end
	end

	return false
end

return CustomConnection
