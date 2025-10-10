local CustomSignal = require(script.Parent)

return function()
	describe("Custom Signal", function()
		it("01. Should create a new signal", function()
			local signal = CustomSignal.new()
			expect(signal).to.be.ok()
		end)

		it("02. Should connect and call functions", function()
			local signal = CustomSignal.new()

			local result = 0
			signal:Connect(function()
				result = 1
			end)

			signal:Fire()

			expect(result).to.be.equal(1)
		end)

		local VARIABLES = 5e3
		it(`03. Should pass {VARIABLES} variables into function`, function()
			local signal = CustomSignal.new()

			local results = {}

			signal:Connect(function(...)
				for i, value in pairs(table.pack(...)) do
					results[i] = value
				end
			end)

			local args = {}
			for i = 1, VARIABLES do
				args[i] = i
			end
			signal:Fire(table.unpack(args))

			for i = 1, VARIABLES do
				expect(results[i]).to.be.equal(i)
			end
		end)

		it("04. Should pass nil into functions", function()
			local signal = CustomSignal.new()

			local a, b, c = 0, 0, 0

			signal:Connect(function(newA, newB, newC)
				a, b, c = newA, newB, newC
			end)

			signal:Fire(1, nil, 3)

			expect(a).to.be.equal(1)
			expect(b).never.to.be.ok()
			expect(c).to.be.equal(3)
		end)

		local FUNCTIONS = 1e6
		it(`05. Should connect {FUNCTIONS} different functions`, function()
			local signal = CustomSignal.new()

			local result = 0

			for i = 1, FUNCTIONS do
				signal:Connect(function()
					result += i
				end)
			end

			signal:Fire()

			-- Sum of algebraic series
			expect(result).to.be.equal(FUNCTIONS * (1 + FUNCTIONS) / 2)
		end)

		local FIRES = 1e6
		it(`06. Should fire {FIRES} different events`, function()
			local signal = CustomSignal.new()

			local result = 0
			signal:Connect(function(arg)
				result += arg
			end)

			for i = 1, FIRES do
				signal:Fire(i)
			end

			-- Sum of algebraic series
			expect(result).to.be.equal(FIRES * (1 + FIRES) / 2)
		end)

		it("07. Should connect and call 'Once' functions", function()
			local signal = CustomSignal.new()

			local result = 0
			signal:Once(function()
				result = 1
			end)

			signal:Fire()

			expect(result).to.be.equal(1)
		end)

		it("08. Should call 'Once' functions only once", function()
			local signal = CustomSignal.new()

			local result = 0
			signal:Once(function(arg)
				result = arg
			end)

			signal:Fire(1)
			signal:Fire(2)

			expect(result).to.be.equal(1)
		end)

		local ONCES = 1e6
		it(`09. Should connect {ONCES} 'Once' functions simultaneously`, function()
			local signal = CustomSignal.new()

			local result = 0
			for _ = 1, ONCES do
				signal:Once(function(arg)
					result += arg
				end)
			end

			signal:Fire(1)
			signal:Fire(2)

			expect(result).to.be.equal(ONCES)
		end)

		local ONCES_2 = 1e6
		it(`10. Should connect and call {ONCES_2} 'Once' functions one by one`, function()
			local signal = CustomSignal.new()

			local result = 0
			for i = 1, ONCES_2 do
				signal:Once(function(arg)
					result += arg
				end)
				signal:Fire(1)

				expect(result).to.be.equal(i)
			end
		end)

		it(`11. Should store event if :Fire() is called before :Connect()`, function()
			local signal = CustomSignal.new()

			local result = 0
			signal:Fire(1)
			signal:Connect(function(arg)
				result = arg
			end)

			expect(result).to.be.equal(1)
		end)

		local STORE_VARIABLES = 5e3
		it(`12. Should store {STORE_VARIABLES} variables in event`, function()
			local signal = CustomSignal.new()

			local results = {}

			local args = {}
			for i = 1, STORE_VARIABLES do
				args[i] = i
			end
			signal:Fire(table.unpack(args))

			signal:Connect(function(...)
				for i, value in pairs(table.pack(...)) do
					results[i] = value
				end
			end)

			for i = 1, STORE_VARIABLES do
				expect(results[i]).to.be.equal(i)
			end
		end)

		local FIRE_EVENTS_STORE = 1e6
		it(
			`13. Should store {FIRE_EVENTS_STORE} :Fire() events before :Connect() is called`,
			function()
				local signal = CustomSignal.new()

				local result = 0

				for i = 1, FIRE_EVENTS_STORE do
					signal:Fire(i)
				end

				signal:Connect(function(arg)
					result += arg
				end)

				-- Sum of algebraic series
				expect(result).to.be.equal(FIRE_EVENTS_STORE * (1 + FIRE_EVENTS_STORE) / 2)
			end
		)

		it(`14. Should store nil in event`, function()
			local signal = CustomSignal.new()

			local a, b, c = 0, 0, 0

			signal:Fire(1, nil, 3)

			signal:Connect(function(argA, argB, argC)
				a, b, c = argA, argB, argC
			end)

			expect(a).to.be.equal(1)
			expect(b).never.to.be.ok()
			expect(c).to.be.equal(3)
		end)

		it(`15. Should store event if :Fire() is called before :Once()`, function()
			local signalOnce = CustomSignal.new()

			local resultOnce = 0
			signalOnce:Fire(1)
			signalOnce:Once(function(arg)
				resultOnce = arg
			end)

			expect(resultOnce).to.be.equal(1)
		end)

		it(`16. Should consume only one event by :Once()`, function()
			local signalOnce = CustomSignal.new()

			local resultOnce = 0

			signalOnce:Fire(1)
			signalOnce:Fire(2)

			signalOnce:Once(function(arg)
				resultOnce = arg
			end)

			expect(resultOnce).to.be.equal(1)

			signalOnce:Once(function(arg)
				resultOnce = arg
			end)

			expect(resultOnce).to.be.equal(2)
		end)

		it(`17. Should disconnect connections`, function()
			local signal = CustomSignal.new()
			local result = 0

			local connection = signal:Connect(function(arg)
				result = arg
			end)

			signal:Fire(1)
			connection:Disconnect()
			signal:Fire(2)

			expect(result).to.be.equal(1)
		end)

		it(`18. Should store events after disconnections`, function()
			local signal = CustomSignal.new()
			local result = 0

			local connection = signal:Connect(function(arg)
				result = arg
			end)

			signal:Fire(1)
			connection:Disconnect()
			expect(result).to.be.equal(1)

			signal:Fire(2)
			connection = signal:Connect(function(arg)
				result = arg
			end)
			expect(result).to.be.equal(2)
		end)

		it(`19. Should disconnect first event in sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Connect(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			connections[1]:Disconnect()
			signal:Fire()

			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT + 1) / 2 - 1)
		end)

		it(`20. Should disconnect last event in sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Connect(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			connections[CONNECTIONS_AMOUNT]:Disconnect()
			signal:Fire()
			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT - 1) / 2)
		end)

		it(`21. Should disconnect middle event in sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Connect(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			local MIDDLE = 5
			connections[MIDDLE]:Disconnect()
			signal:Fire()
			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT + 1) / 2 - MIDDLE)
		end)

		it(`22. Should disconnect :Once connections`, function()
			local signal = CustomSignal.new()
			local result = 0

			local connection = signal:Once(function(arg)
				result = arg
			end)

			connection:Disconnect()
			signal:Fire(1)

			expect(result).to.be.equal(0)
		end)

		it(`23. Should store events after :Once disconnections`, function()
			local signal = CustomSignal.new()
			local result = 0

			local connection = signal:Connect(function(arg)
				result = arg
			end)

			connection:Disconnect()
			signal:Fire(1)
			expect(result).to.be.equal(0)

			connection = signal:Connect(function(arg)
				result = arg
			end)
			expect(result).to.be.equal(1)
		end)

		it(`24. Should disconnect first event in :Once sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Once(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			connections[1]:Disconnect()
			signal:Fire()

			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT + 1) / 2 - 1)
		end)

		it(`25. Should disconnect last event in :Once sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Once(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			connections[CONNECTIONS_AMOUNT]:Disconnect()
			signal:Fire()
			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT - 1) / 2)
		end)

		it(`26. Should disconnect middle event in :Once sequence`, function()
			local signal = CustomSignal.new()
			local result = 0

			local CONNECTIONS_AMOUNT = 20
			local connections = {}

			for i = 1, CONNECTIONS_AMOUNT do
				local add = i
				local connection = signal:Once(function()
					result += add
				end)
				table.insert(connections, connection)
			end

			local MIDDLE = 5
			connections[MIDDLE]:Disconnect()
			signal:Fire()
			expect(result).to.be.equal(CONNECTIONS_AMOUNT * (CONNECTIONS_AMOUNT + 1) / 2 - MIDDLE)
		end)
	end)
end
