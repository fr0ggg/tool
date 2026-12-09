-- LUPO DI GHIACCIO (stella D): il lupo soffia una nebbia gelata ("HHHFFF...") e trotta in curva attorno al
-- nemico lasciando IMPRONTE di ghiaccio: chi ci passa sopra scivola e rallenta. Poi un cerchio azzurro si
-- accende sotto il nemico, il lupo ci balza sopra e lo chiude in una CUCCIA di ghiaccio col tetto a punta
-- ("A CUCCIA!"). La cuccia trema, si crepa... e scoppia in schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local DARK = Color3.fromRGB(40, 70, 110)

	local function frost(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		S.hold(me, 3.8)
		local from = me.pos
		local tp0 = G.pos(t)
		local dir = G.flatDir(from, tp0)
		me.facing = dir
		S.say(model, "HHHFFF...", c, 0.8)
		S.fx("cone", { c = c, dir = dir, from = from + UP * 1.5, range = 10 })
		S.show("smoke", from + dir * 4 + UP, { c = c, n = 6, r = 4 })
		-- trotto in curva con le impronte di ghiaccio
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local paws, nPaw = {}, 0
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			local p = S.ground(from:Lerp(tp0, a * 0.6) + side * math.sin(a * math.pi) * 6)
			me.facing = (p - me.pos).Magnitude > 0.05 and G.flatDir(me.pos, p) or me.facing
			me.pos = p
			if a * 6 >= nPaw + 1 and nPaw < 6 then
				nPaw = nPaw + 1
				paws[nPaw] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = c, mat = "Ice", transp = 0.2, life = 3.6,
					cf = CFrame.new(p + UP * 0.1 + side * ((nPaw % 2 == 0) and 0.6 or -0.6)) * CFrame.Angles(0, 0, math.pi / 2) })
			end
		end)
		-- chi pesta un'impronta scivola
		S.loop(function()
			if not S.alive(rec) then
				return false
			end
			for i = 1, nPaw do
				if paws[i].Parent then
					local list = S.targets(me.team, paws[i].Position, 1.6)
					for j = 1, #list do
						S.status(list[j].u, "slow", 1, 0.5, me)
					end
				end
			end
			return true
		end, 3.6)
		local spot
		S.seq({
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				spot = S.ground(t.alive and G.pos(t) or tp0)
				S.warn(spot, 4.5, 0.6, c)
				local a0 = me.pos
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = a0:Lerp(spot, a)
						me.hover = math.sin(a * math.pi) * 5
					end
				end)
			end },
			{ 1.7, function()
				if not (me.alive and S.alive(rec) and spot) then
					return
				end
				me.hover = 0
				S.hit(me, spot, 4.5, 6 * k, { knock = 0, freeze = 1.6, fx = item.fx, bag = rec })
				S.show("label", spot + UP * 7, { tx = "A CUCCIA!", c = c })
				-- la cuccia di ghiaccio: scatola, tetto a due falde, porticina scura
				local f = dir
				local base = S.face(spot, f)
				local box = S.part({ size = Vector3.new(5, 4, 5), color = c, mat = "Ice", transp = 0.35, life = 1.62, cf = base * CFrame.new(0, 2, 0) })
				local r1 = S.part({ shape = "Wedge", size = Vector3.new(5.6, 2, 2.9), color = c, mat = "Ice", transp = 0.2, life = 1.62,
					cf = base * CFrame.new(0, 5, -1.4) * CFrame.Angles(0, math.pi, 0) })
				local r2 = S.part({ shape = "Wedge", size = Vector3.new(5.6, 2, 2.9), color = c, mat = "Ice", transp = 0.2, life = 1.62,
					cf = base * CFrame.new(0, 5, 1.4) })
				local door = S.part({ size = Vector3.new(1.8, 2.4, 0.2), color = DARK, life = 1.62, cf = base * CFrame.new(0, 1.2, -2.55) })
				-- trema e si crepa (avviso dello scoppio)
				S.seq({ { 1.0, function()
					S.warn(spot, 5, 0.6, c)
					local parts = { box, r1, r2, door }
					local cfs = {}
					for i = 1, 4 do
						cfs[i] = parts[i].CFrame
					end
					S.anim(0.6, function(a)
						for i = 1, 4 do
							if parts[i].Parent then
								parts[i].CFrame = cfs[i] + Vector3.new(math.sin(a * 70) * 0.2, 0, math.cos(a * 60) * 0.2)
							end
						end
					end)
				end } })
			end },
			{ 3.3, function()
				if not (S.alive(rec) and spot) then
					return
				end
				S.show("props", spot + UP * 2, { c = c, n = 12, mode = "wedge" })
				S.fx("nova", { pos = spot, r = 5, c = c })
				S.hit(me, spot, 5, 5 * k, { knock = 35, up = 15, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				next = G.now() + 1,
				fn = function(me, t)
					return frost(me, t, rec)
				end,
			}
		end,
	}
end
