-- PARKOUR (stella E, potere): invece del salto normale fai una corsa acrobatica nell'aria. Sotto i tuoi
-- piedi spuntano piattaforme blu sospese, una dopo l'altra, ognuna piu' alta e piu' vicina al nemico:
-- rimbalzi su ciascuna ("HOP!", "HOP!", "HOOP!") e la piattaforma si schiaccia e sparisce. Sotto il
-- nemico compare un'ombra che si allarga (l'avviso): l'ultimo salto ti fa atterrare sulla sua testa,
-- "STOMP!", e lui resta schiacciato basso basso per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAD = Color3.fromRGB(60, 140, 255)
	local SHADOW = Color3.fromRGB(20, 20, 30)

	-- velocita' per arrivare da "from" a "to" in T secondi con la gravita'
	local function launch(from, to, T)
		local g = workspace.Gravity
		local d = to - from
		return Vector3.new(d.X / T, (d.Y + 0.5 * g * T * T) / T, d.Z / T)
	end

	local function pad(at, c)
		local p = S.part({ size = Vector3.new(4, 0.5, 4), cf = CFrame.new(at), color = c, neon = true, transp = 0.2, life = 1.4 })
		local rim = S.part({ size = Vector3.new(4.4, 0.25, 4.4), cf = CFrame.new(at - UP * 0.3), color = Color3.new(1, 1, 1), transp = 0.4, life = 1.4 })
		S.anim(0.25, function(a)
			if p.Parent then
				p.Size = Vector3.new(4, 0.5, 4) * (0.3 + 0.7 * S.ease.back(a))
			end
		end)
		return p, rim
	end

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[2] or PAD
		local fxc = G.fxColor(item.fx, c)
		local start = S.ground(G.pos(u))
		local e = S.enemy(u, 45)
		local goal = e and S.ground(G.pos(e)) or S.front(u, 18, ps.aim)
		local hops = { 0.0, 0.55, 1.1 }
		local words = { "HOP!", "HOP!", "HOOP!" }
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		for i = 1, 3 do
			G.after(hops[i] + 0.01, function()
				if not (u.alive and u.root) then
					return
				end
				local here = u.root.Position
				-- la piattaforma appare sotto i piedi; la prossima e' piu' alta e piu' avanti
				local p, rim = pad(here - UP * 3, c)
				S.say(p, words[i], c, 0.5)
				local nextAt = start:Lerp(goal, i * 0.22) + UP * (6 + i * 5)
				G.motion(u, "impulse", launch(here, nextAt, 0.5))
				S.fx("jump", { pos = p.Position, c = c })
				S.anim(0.3, function(a)
					if p.Parent then
						p.Size = Vector3.new(4 + a, 0.5 * (1 - a * 0.7), 4 + a)
					end
				end, function()
					S.fade(p, 0.3)
					S.fade(rim, 0.3)
				end)
			end, "parkour salto " .. i)
		end
		-- l'ombra sotto il nemico: mira bloccata qui, avviso 0,8 s
		local land
		S.seq({
			{ 1.0, function()
				local e2 = S.enemy(u, 45)
				land = e2 and S.ground(G.pos(e2)) or goal
				local sh = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), cf = CFrame.new(land + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = SHADOW, transp = 0.4, life = 1.2 })
				S.anim(0.8, function(a)
					if sh.Parent then
						sh.Size = Vector3.new(0.12, R * 2 * a, R * 2 * a)
					end
				end, function()
					S.remove(sh, 0.3)
				end)
				S.warn(land, R, 0.8, fxc)
			end },
			{ 1.6, function()
				if u.alive and u.root and land then
					G.motion(u, "impulse", launch(u.root.Position, land + UP * 3, 0.25))
					S.fx("dash", { c = c, model = u.model })
				end
			end },
			{ 1.82, function()
				if not (u.alive and land) then
					return
				end
				S.show("label", land + UP * 5, { tx = "STOMP!", c = c, size = 1.3 })
				S.fx("thud", { pos = land, r = R })
				S.shake(land, 1)
				local _, list = S.hit(u, land, R, 14 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 1.5, 1, u)
					S.show("glyphs", list[i].u, { tx = "*", c = Color3.new(1, 1, 0.6), n = 5, mode = "orbit", dur = 1.2 })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
