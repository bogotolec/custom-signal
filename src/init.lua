--!strict

local CustomSignal = {}
CustomSignal.__index = CustomSignal

local Types = require(script.CustomSignalTypes)
local CustomConnection = require(script.CustomConnection)

type PrivateCustomSignal<T...> = Types.PrivateCustomSignal<T...>

export type CustomSignal<T...> = Types.PublicCustomSignal<T...>
export type CustomConnection<T...> = Types.PublicCustomConnection<T...>

--[=[
	Creates a new instance of `CustomSignal`,
	which has the same interface as `BindableEvent`.
]=]
function CustomSignal.new<T...>(): Types.PublicCustomSignal<T...>
	local self = {}

	local signal = setmetatable(self :: any, CustomSignal)

	return signal
end

function fireToAllConnections<T...>(self: PrivateCustomSignal<T...>, ...: T...)
	local connection = self._headConnection
	while connection do
		connection._func(...)
		connection = connection._nextConnection
	end

	local onceConnection = self._headOnceConnection
	while onceConnection do
		onceConnection._func(...)
		onceConnection:Disconnect()
		onceConnection = onceConnection._nextConnection
	end
end

local function flushEvents<T...>(self: PrivateCustomSignal<T...>)
	while self._headEvent and (self._headConnection or self._headOnceConnection) do
		local event = self._headEvent
		fireToAllConnections(self, table.unpack(event._event))

		self._headEvent = event._next
		event._next = nil
		table.clear(event)

		if not self._headEvent then
			self._tailEvent = nil
		end
	end
end

local function storeEvent<T...>(self: PrivateCustomSignal<T...>, ...: T...)
	local newEvent: Types.StoredEvent<T...> = {
		_event = table.pack(...),
	}
	if self._tailEvent then
		self._tailEvent._next = newEvent
	end

	if not self._headEvent then
		self._headEvent = newEvent
	end

	self._tailEvent = newEvent
end

--[=[
	Creates a new connection, which will trigger
	provided function every time when `:Fire()`
	is called.

	### **Sideeffect**

	Provided function can be called
	immediately, even before the connection is returned,
	if this CustomSignal invoked `:Fire()` before and
	no other connection is connected, flushing all stored
	events.
]=]
function CustomSignal.Connect<T...>(
	self: PrivateCustomSignal<T...>,
	func: (T...) -> ()
): Types.PublicCustomConnection<T...>
	local newConnection = CustomConnection.new(func, self, self._tailConnection)
	if self._tailConnection then
		self._tailConnection._nextConnection = newConnection
	end

	if not self._headConnection then
		self._headConnection = newConnection
	end
	self._tailConnection = newConnection

	flushEvents(self)

	return newConnection
end

--[=[
	Invokes all connected functions with provided arguments.
	If there is no connected functions yet, stores arguments
	and invokes newly created connection with such arguments
	immediately.
]=]
function CustomSignal.Fire<T...>(self: PrivateCustomSignal<T...>, ...: T...)
	if self._headConnection or self._headOnceConnection then
		fireToAllConnections(self, ...)
	else
		storeEvent(self, ...)
	end
end

--[=[
	Creates a new connection, which will trigger
	provided function once when `:Fire()`
	is called.

	### **Sideeffect**

	Provided function can be called
	immediately, even before the connection is returned,
	if this CustomSignal invoked `:Fire()` before and
	no other connection is connected, flushing a single stored
	events.
]=]
function CustomSignal.Once<T...>(
	self: PrivateCustomSignal<T...>,
	func: (T...) -> ()
): Types.PublicCustomConnection<T...>
	local newConnection = CustomConnection.new(func, self, self._tailOnceConnection)
	if self._tailOnceConnection then
		self._tailOnceConnection._nextConnection = newConnection
	end

	if not self._headOnceConnection then
		self._headOnceConnection = newConnection
	end
	self._tailOnceConnection = newConnection

	flushEvents(self)

	return newConnection
end

return CustomSignal
