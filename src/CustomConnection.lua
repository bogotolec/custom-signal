--!strict

local Types = require(script.Parent.CustomSignalTypes)

type CustomConnection<T...> = Types.PrivateCustomConnection<T...>

local CustomConnection = {}
CustomConnection.__index = CustomConnection

function CustomConnection.new<T...>(
	func: (T...) -> (),
	signal: Types.PrivateCustomSignal<T...>,
	previousConnection: CustomConnection<T...>?
): CustomConnection<T...>
	local self = {
		_func = func,
		_signal = signal,
		_prevConnection = previousConnection,
	}

	local connection = setmetatable(self :: any, CustomConnection)

	return connection
end

function CustomConnection.Disconnect<T...>(self: CustomConnection<T...>): boolean
	if self._nextConnection then
		self._nextConnection._prevConnection = self._prevConnection
	end

	if self._prevConnection then
		self._prevConnection._nextConnection = self._nextConnection
	end

	if self._signal._headConnection == self then
		self._signal._headConnection = self._nextConnection
	end

	if self._signal._headOnceConnection == self then
		self._signal._headOnceConnection = self._nextConnection
	end

	return true
end

return CustomConnection
