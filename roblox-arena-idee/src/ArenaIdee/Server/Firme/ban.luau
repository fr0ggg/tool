-- BAN (stella E, arma): le martellate normali restano. Al primo colpo e poi ogni 3, "SENTENZA!":
-- alle tue spalle si alza un martellone da giudice gigante e davanti a te si accende un cerchio rosso
-- sopra un ceppo di legno. Il martello batte due volte sul ceppo ("TOC! TOC!", 0,8 s di avviso),
-- poi si abbatte: chi e' nel cerchio viene sparato in alto e lontano e per 2 s gli gira sopra la
-- testa un timbro rosso "BANNATO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 30, 40)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local WOOD = Color3.fromRGB(110, 70, 40)

	-- timbro rosso che gira sopra la testa del bannato
	local function stamp(t)
		local plate = S.part({ size = Vector3.new(3.4, 1.4, 0.2), color = RED, neon = true, transp = 0.1, life = 2.1 })
		S.say(plate, "BANNATO", Color3.new(1, 1, 1), 2)
		S.anim(2, function(a)
			if plate.Parent and t.model and t.model.Parent then
				plate.CFrame = CFrame.new(G.pos(t) + UP * 4.5) * CFrame.Angles(0, a * 9, 0)
			end
		end, function()
			if plate.Parent then
				S.fx("poof", { pos = plate.Position, r = 2, c = RED })
				S.remove(plate)
			end
		end)
	end

	local function sentence(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local spot = S.ground(G.pos(u) + dir * 7 * sz)
		local R = 4.5 * sz
		S.say(u.model, "SENTENZA!", GOLD, 1)
		S.warn(spot, R, 0.8, c)
		local block = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3), cf = CFrame.new(spot + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2), color = WOOD, life = 1.6 })
		-- il martellone: si alza dietro, batte due volte sul ceppo, poi cala
		local hammer = S.model(item, { height = 7 * sz })
		local pivot = S.ground(G.pos(u)) + dir * 0.5 + UP * 1.2
		local function swing(ang)
			if hammer.Parent then
				S.place(hammer, S.face(pivot, dir) * CFrame.Angles(ang, 0, 0))
			end
		end
		local keys = { { 0, 0.6 }, { 0.2, -0.9 }, { 0.32, 0.3 }, { 0.45, -0.9 }, { 0.58, 0.9 }, { 0.8, -1.57 } }
		S.anim(0.8, function(a)
			local tt = a * 0.8
			for i = 1, #keys - 1 do
				local k0, k1 = keys[i], keys[i + 1]
				if tt >= k0[1] and tt <= k1[1] then
					local b = (tt - k0[1]) / (k1[1] - k0[1])
					swing(k0[2] + (k1[2] - k0[2]) * b * b)
				end
			end
		end)
		S.seq({
			{ 0.2, function()
				S.show("label", spot + UP * 3, { tx = "TOC!", c = GOLD, size = 0.6 })
			end },
			{ 0.45, function()
				S.show("label", spot + UP * 3.5, { tx = "TOC!", c = GOLD, size = 0.8 })
			end },
			{ 0.8, function()
				swing(-1.57)
				S.remove(block)
				S.fx("crater", { pos = spot, r = R })
				S.shake(spot, 2)
				S.show("ring", spot, { c = c, r = R * 1.5 })
				local _, list = S.hit(u, spot, R, 12 * k, { knock = 110, up = 70, fx = item.fx, bag = w })
				for i = 1, #list do
					stamp(list[i].u)
				end
				if #list > 0 then
					S.show("label", spot + UP * 5, { tx = "BAN!", c = c })
				end
				S.fade(hammer, 0.5)
			end },
		})
		S.remove(hammer, 2)
		item.ready = G.now() + math.max(item.cd or 1, 1.2)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return sentence(ps, item, w)
		end,
	}
end
