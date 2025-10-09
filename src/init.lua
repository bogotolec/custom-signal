--!strict

local CustomSignal = {}
CustomSignal.__index = CustomSignal

local Types = require(script.CustomSignalTypes)
local CustomConnection = require(script.CustomConnection)

export type CustomSignal<T...> = Types.CustomSignal<T...>

--[=[
	Creates a new instance of `CustomSignal`,
	which has the same interface as `BindableEvent`.
]=]
function CustomSignal.new<T...>(): CustomSignal<T...>
	local self = {
		_storedEvents = {},
		_storePopIndex = 1,
		_storePushIndex = 1,
	}

	local signal = setmetatable(self :: any, CustomSignal)

	return signal
end

function fireToAllConnections<T...>(self: CustomSignal<T...>, ...: T...)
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

local function flushEvents<T...>(self: CustomSignal<T...>)
	if next(self._storedEvents) then
		while
			self._storePopIndex ~= self._storePushIndex
			and (self._headConnection or self._headOnceConnection)
		do
			fireToAllConnections(self, table.unpack(self._storedEvents[self._storePopIndex]))
			self._storedEvents[self._storePopIndex] = nil
			self._storePopIndex += 1
		end
	end
end

local function storeEvent<T...>(self: CustomSignal<T...>, ...: T...)
	self._storedEvents[self._storePushIndex] = table.pack(...)
	self._storePushIndex += 1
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
	self: CustomSignal<T...>,
	func: (T...) -> ()
): Types.CustomConnection<T...>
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
	`Deprecated`

	TODO make the method private
]=]
function CustomSignal:_Disconnect(index: number): boolean
	if self._connections[index] then
		self._connections[index] = nil
		return true
	end

	return false
end

--[=[
	Invokes all connected functions with provided arguments.
	If there is no connected functions yet, stores arguments
	and invokes newly created connection with such arguments
	immediately.
]=]
function CustomSignal.Fire<T...>(self: CustomSignal<T...>, ...: T...)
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
	self: CustomSignal<T...>,
	func: (T...) -> ()
): Types.CustomConnection<T...>
	local newConnection = CustomConnection.new(func, self, self._tailConnection)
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

--[=[
	`Deprecated`

	TODO make the method private
]=]
function CustomSignal:_DisconnectOnce(index: number): boolean
	if self._onceConnections[index] then
		self._onceConnections[index] = nil
		return true
	end

	return false
end

return CustomSignal
