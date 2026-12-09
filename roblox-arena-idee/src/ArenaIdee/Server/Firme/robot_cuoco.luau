-- ROBOT CUOCO (stella N, summon): il robot chef spara le sue fiammate come sempre. Ogni tanto pero' legge la
-- ricetta olografica ALLA LETTERA: "MONTARE A NEVE!". Frulla come un matto col braccio-frusta e sopra il
-- nemico si gonfia una nuvoletta che gli NEVICA addosso (il cerchio azzurro avvisa): resta lento e gelato.
-- Poi "ERRORE... CORREGGO: FLAMBE'!": il cerchio diventa rosso e la neve si trasforma in una fiammata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(235, 245, 255)
	local FIRE = Color3.fromRGB(255, 120, 40)
	local HOLO = Color3.fromRGB(120, 230, 255)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function recipe(me, target, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local fxc = G.fxColor(item.fx, FIRE)
		S.hold(me, 2.7)
		local P = S.ground(G.pos(target))
		local L = 3
		-- il braccio-frusta: manico e tre fili che girano davanti al robot
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.35, 0.35), color = cS, mat = "Metal", life = L })
		local wires = {}
		for i = 1, 3 do
			wires[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.5, 1.5), color = STEEL, mat = "Metal", transp = 0.1, life = L })
		end
		local cloud = {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = SNOW, transp = 0.15, life = L })
		end
		local st = { spin = 0, puff = 0 }
		S.loop(function(dt)
			if not (handle.Parent and model.Parent) then
				return false
			end
			st.spin = st.spin + dt * 25
			local f = me.facing or Vector3.new(0, 0, -1)
			local hp = me.pos + UP * 2.2 + f * 2
			local cf = CFrame.lookAt(hp, hp + f)
			handle.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 3 do
				wires[i].CFrame = cf * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, 0, st.spin + i * 1.05) * CFrame.Angles(0, math.pi / 2, 0)
			end
			for i = 1, 3 do
				local s = 3.5 * st.puff
				cloud[i].Size = Vector3.new(s, s * 0.8, s)
				cloud[i].CFrame = CFrame.new(P + UP * 9 + Vector3.new((i - 2) * 2.2, math.sin(st.spin * 0.1 + i) * 0.3, 0))
			end
			return true
		end, L)
		S.show("holo", model, { tx = "RICETTA", c = HOLO, dur = 1.3 })
		S.say(model, "MONTARE A NEVE!", HOLO, 1)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.2)
		S.anim(0.5, function(a)
			st.puff = S.ease.back(a)
		end)
		S.warn(P, 4.5, 1.0, SNOW)
		S.show("glyphs", P, { tx = "*", c = SNOW, c2 = HOLO, n = 20, r = 4, dur = 1.2, mode = "rain" })
		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "A NEVE!", c = SNOW })
				S.hit(me, P, 4.5, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				S.say(model, "ERRORE... CORREGGO: FLAMBE'!", fxc, 1)
				S.show("glitch", model, { c = fxc, dur = 0.6 })
				S.warn(P, 4.5, 0.7, fxc)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				for i = 1, 3 do
					S.fade(cloud[i], 0.3)
				end
				S.fx("geyser", { c = fxc, pos = P, r = 4 })
				S.fx("cone", { c = fxc, dir = UP, from = P, range = 10 })
				S.show("smoke", P + UP * 3, { c = Color3.fromRGB(230, 230, 230), n = 6 })
				S.show("label", P + UP * 7, { tx = "FLAMBE'!", c = fxc, size = 1.2 })
				local _, list = S.hit(me, P, 4.5, 10 * k, { knock = 12, up = 20, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "burn", 1.5, 1, me)
				end
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end },
			{ 2.4, function()
				if model.Parent then
					S.say(model, "CHEF STELLATO!", cS, 0.7)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 35,
				pause = 2.7,
				fn = function(me, target)
					return recipe(me, target, rec)
				end,
			}
		end,
	}
end
