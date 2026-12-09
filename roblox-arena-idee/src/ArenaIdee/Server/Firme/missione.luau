-- MISSIONE (stella F, evocazione): il piccione messaggero bersaglia come sempre, ma ogni tanto consegna
-- una MISSIONE al nemico: sopra la sua testa si srotola una pergamena con tre caselle vuote. Il piccione
-- fa tre picchiate, una per casella (ogni volta prima un cerchio d'avviso sotto il nemico): a ogni colpo
-- una casella diventa verde, "V!". Alla terza: "MISSIONE COMPIUTA!", coriandoli e il piccione fa l'inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 225, 180)
	local WOOD = Color3.fromRGB(130, 85, 45)
	local DONE = Color3.fromRGB(60, 200, 80)

	local function quest(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.new(1, 1, 1))
		S.hold(me, 3.8)
		local home = me.pos or G.pos(me)
		S.say(model, "CONSEGNA!", PAPER, 0.7)
		-- la pergamena: foglio, due rulli, tre caselle
		local sheet = S.part({ size = Vector3.new(0.1, 2, 0.1), color = PAPER, mat = "Fabric", life = 4 })
		local rolls = { S.part({ shape = "Cylinder", size = Vector3.new(2.3, 0.4, 0.4), color = WOOD, life = 4 }), S.part({ shape = "Cylinder", size = Vector3.new(2.3, 0.4, 0.4), color = WOOD, life = 4 }) }
		local boxes = {}
		for i = 1, 3 do
			boxes[i] = S.part({ size = Vector3.new(0.7, 0.7, 0.15), color = Color3.fromRGB(70, 60, 50), life = 4 })
		end
		local open = 0
		S.loop(function(dt, tt)
			if tt > 3.7 or not sheet.Parent then
				for _, p in ipairs({ sheet, rolls[1], rolls[2], boxes[1], boxes[2], boxes[3] }) do
					S.fade(p, 0.3)
				end
				return false
			end
			open = math.min(1, tt / 0.3)
			local at = (t.alive and G.pos(t) or home) + UP * 6
			-- il foglio guarda verso il piccione
			local mp = me.pos or home
			local d = Vector3.new(mp.X - at.X, 0, mp.Z - at.Z)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, 1)
			end
			local cf = CFrame.lookAt(at, at + d.Unit)
			local wd = 0.2 + 4.8 * open
			sheet.Size = Vector3.new(wd, 2, 0.1)
			sheet.CFrame = cf
			rolls[1].CFrame = cf * CFrame.new(-wd / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			rolls[2].CFrame = cf * CFrame.new(wd / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				boxes[i].CFrame = cf * CFrame.new((i - 2) * 1.4 * open, 0, -0.1)
			end
			return true
		end, 4)
		local got = 0
		for i = 1, 3 do
			local t0 = 0.3 + (i - 1) * 1.05
			local spot
			S.seq({
				{ t0, function()
					if t.alive and me.alive then
						spot = S.ground(G.pos(t))
						S.warn(spot, 3, 0.6, c)
					end
				end },
				{ t0 + 0.4, function()
					if not (spot and me.alive and model.Parent) then
						return
					end
					-- picchiata sul punto e ritorno
					local from = me.pos or home
					local low = Vector3.new(spot.X, from.Y, spot.Z)
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(60)), 0.1)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-60)), 0.1)
					S.anim(0.6, function(a)
						if me.alive then
							me.pos = from:Lerp(low, math.sin(a * math.pi))
						end
					end, function()
						if model.Parent then
							S.pose(model, "WingL", CFrame.new(), 0.15)
							S.pose(model, "WingR", CFrame.new(), 0.15)
						end
					end)
				end },
				{ t0 + 0.7, function()
					if not (spot and me.alive and S.alive(rec)) then
						return
					end
					local n = S.hit(me, spot, 3, 4 * k, { knock = 8, fx = item.fx, bag = rec })
					local b = boxes[i]
					if n > 0 then
						got = got + 1
						if b.Parent then
							b.Color = DONE
							b.Material = Enum.Material.Neon
						end
						S.show("label", spot + UP * 4, { tx = "V!", c = DONE, size = 0.9 })
					else
						if b.Parent then
							b.Color = Color3.fromRGB(220, 50, 50)
						end
						S.say(spot + UP * 3, "MANCATO", Color3.fromRGB(220, 50, 50), 0.5)
					end
				end },
			})
		end
		S.seq({ { 3.3, function()
			if not (me.alive and model.Parent) then
				return
			end
			if got >= 3 then
				S.show("label", model, { tx = "MISSIONE COMPIUTA!", c = DONE, size = 1.1 })
				S.show("confetti", model, { c = PAPER, c2 = DONE, n = 25 })
			else
				S.say(model, "MISSIONE: " .. got .. "/3", PAPER, 0.8)
			end
			-- l'inchino
			S.pose(model, "Head", CFrame.Angles(math.rad(40), 0, 0), 0.2)
			G.after(0.5, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end, "missione inchino")
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 35,
				pause = 3.8,
				fn = function(me, t)
					return quest(me, t, rec)
				end,
			}
		end,
	}
end
