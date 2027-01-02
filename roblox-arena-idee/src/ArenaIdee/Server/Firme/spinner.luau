-- SPINNER (stella E, arma): i colpi normali restano. Al primo colpo e poi ogni 5 lo spinner ti sale sul
-- dito e gira sempre piu' forte ("VRRRR...") finche' non si illumina; intanto sul nemico compare un
-- cerchio azzurro. Poi lo lanci di taglio: vola dritto, si pianta sul nemico e lo sega girando ("ZZZIIING!")
-- spingendolo indietro a ogni giro. Alla fine torna da solo sul dito ("TAC!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(90, 190, 255)
	local SILVER = Color3.fromRGB(200, 205, 215)

	local function makeSpinner(c1, c2)
		local parts = { S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.7, 0.7), color = c2, mat = "Metal", life = 4 }) }
		for i = 1, 3 do
			parts[#parts + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.9, 0.9), color = c1, life = 4 })
		end
		return parts
	end
	local function draw(parts, pos, ang, glow)
		for i = 1, #parts do
			local p = parts[i]
			if p.Parent then
				local off = Vector3.new(0, 0, 0)
				if i > 1 then
					local a = ang + (i - 1) * math.pi * 2 / 3
					off = Vector3.new(math.cos(a), 0, math.sin(a)) * 0.8
				end
				p.CFrame = CFrame.new(pos + off) * CFrame.Angles(0, ang, math.pi / 2)
				if i > 1 then
					p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
				end
			end
		end
	end

	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or SKY
		local c2 = item.colors[2] or SILVER
		local ce = G.fxColor(item.fx, c1)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		local e = S.enemy(u, 30)
		local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
		local parts = makeSpinner(c1, c2)
		local hand = function()
			return G.pos(u) + UP * 2.5 + S.dir(u, ps.aim) * 1.2
		end
		S.say(u.model, "VRRRR...", ce, 0.7)
		S.warn(P, 3.2, 0.7, ce)
		local ang = 0
		local phase, t0 = 0, 0
		local pos = hand()
		local seen = 0
		S.loop(function(dt, t)
			if not u.alive then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return false
			end
			if phase == 0 then
				-- sul dito: gira sempre piu' veloce
				ang = ang + dt * (6 + t * 40)
				pos = hand()
				draw(parts, pos, ang, t > 0.4)
				if t >= 0.7 then
					phase = 1
					t0 = t
					S.say(u.model, "VAI!", ce, 0.4)
				end
			elseif phase == 1 then
				-- vola di taglio verso il punto segnato
				ang = ang + dt * 40
				local goal = P + UP * 2
				local d = goal - pos
				local step = 70 * dt
				if d.Magnitude <= step then
					pos = goal
					phase = 2
					t0 = t
					S.show("label", P + UP * 4, { tx = "ZZZIIING!", c = ce })
				else
					pos = pos + d.Unit * step
				end
				draw(parts, pos, ang, true)
			elseif phase == 2 then
				-- sega: tre colpi, ognuno spinge indietro
				ang = ang + dt * 50
				draw(parts, pos + Vector3.new(0, math.sin(t * 30) * 0.15, 0), ang, true)
				if t - t0 >= seen * 0.3 and seen < 3 then
					seen = seen + 1
					S.fx("pop", { pos = pos, r = 1.5, c = c2 })
					S.hit(u, P, 3.2, 3 * k, { knock = 22, fx = item.fx, bag = w })
				end
				if t - t0 >= 0.9 then
					phase = 3
				end
			else
				-- torna sul dito
				ang = ang + dt * 30
				local goal = hand()
				local d = goal - pos
				local step = 60 * dt
				if d.Magnitude <= step then
					S.say(u.model, "TAC!", c2, 0.4)
					for i = 1, #parts do
						S.remove(parts[i])
					end
					return false
				end
				pos = pos + d.Unit * step
				draw(parts, pos, ang, false)
			end
			return true
		end, 4)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return throw(ps, item, w)
		end,
	}
end
