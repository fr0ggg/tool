-- FORBICI (stella D, arma): i colpi normali restano. Ogni tanto, se c'e' un nemico vicino, davanti a lui
-- compaiono due lame giganti che si aprono e chiudono "CIC CIC" mentre attorno ai suoi piedi si
-- disegna una linea tratteggiata (l'avviso). "ZAC!": il nemico viene ritagliato come una figurina:
-- una sagoma di carta piatta col suo colore gli resta addosso, il vento la fa svolazzare e lui ondeggia
-- lento e stordito. Poi la carta si rigonfia di colpo: "POP!" e chi e' vicino viene spinto via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local PAPER = Color3.fromRGB(250, 248, 235)

	local function cutout(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local t = S.enemy(u, 16)
		if not t then
			return false
		end
		w.cutAt = G.now()
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local tp = S.ground(G.pos(t))
		local face = G.flatDir(G.pos(u), tp)
		local th = math.clamp(t.height or 5, 3, 9)
		-- le due lame
		local blades = {}
		for i = 1, 2 do
			blades[i] = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.9, th * 0.9), color = STEEL, mat = "Metal", life = 1.4 })
		end
		local ringA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = c, life = 1.4 })
		S.anim(0.65, function(a)
			local open = math.abs(math.sin(a * math.pi * 2)) * 0.7
			local pivot = S.face(tp + UP * (th * 0.55) - face * 2.2, face) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				blades[i].CFrame = pivot * CFrame.Angles(s * open, 0, 0) * CFrame.new(0, 0, -th * 0.45)
			end
			ringA.CFrame = pivot * CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.pi / 2, 0)
		end)
		S.say(u.model, "CIC CIC!", STEEL, 0.7)
		-- linea tratteggiata attorno ai piedi
		for i = 1, 8 do
			local ang = i * math.pi / 4
			S.part({ size = Vector3.new(0.9, 0.08, 0.2), cf = CFrame.new(tp + Vector3.new(math.cos(ang) * 2.4, 0.1, math.sin(ang) * 2.4)) * CFrame.Angles(0, -ang + math.pi / 2, 0), color = c, neon = true, life = 0.75 })
		end
		S.warn(tp, 2.6, 0.65, c)
		local victim, popAt = nil, nil
		S.seq({
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.show("label", tp + UP * (th + 1), { tx = "ZAC!", c = c })
				local _, hits = S.hit(u, tp, 2.6, 10 * k, { knock = 0, fx = item.fx, bag = w })
				local v = hits and hits[1] and hits[1].u
				if not v then
					return
				end
				S.status(v, "stun", 0.5)
				S.status(v, "slow", 1.8)
				-- la sagoma di carta che svolazza
				local sheet = S.part({ size = Vector3.new(th * 0.5, th, 0.08), color = PAPER, life = 2 })
				local edge = S.part({ size = Vector3.new(th * 0.56, th * 1.06, 0.04), color = c, neon = true, transp = 0.4, life = 2 })
				S.say(sheet, "FRUSH...", PAPER, 1)
				S.anim(1.5, function(a)
					if not (sheet.Parent and v.alive) then
						return
					end
					local p = G.pos(v) + Vector3.new(math.sin(a * 9) * 1.2, 0.5 + math.sin(a * 13) * 0.5, math.cos(a * 7) * 1.2)
					local cf = CFrame.new(p) * CFrame.Angles(math.sin(a * 11) * 0.5, a * 10, math.sin(a * 8) * 0.4)
					sheet.CFrame = cf
					edge.CFrame = cf * CFrame.new(0, 0, -0.05)
				end, function()
					S.remove(sheet)
					S.remove(edge)
				end)
				victim = v
			end },
			{ 1.5, function()
				if victim and victim.alive then
					popAt = S.ground(G.pos(victim))
					S.warn(popAt, 3.5, 0.7, PAPER)
				end
			end },
			-- la carta si rigonfia
			{ 2.2, function()
				if not (u.alive and popAt) then
					return
				end
				local p = popAt
				S.show("label", p + UP * (th + 1), { tx = "POP!", c = PAPER })
				S.show("ring", p, { c = PAPER, r = 4 })
				S.hit(u, p, 3.5, 4 * k, { knock = 45, bag = w })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.cutAt and G.now() - w.cutAt < 3.5) then
				return false
			end
			return cutout(ps, item, w)
		end,
	}
end
