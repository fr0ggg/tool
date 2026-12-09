-- CRISTALLO DI ENERGIA (stella L, buff): colpi piu' forti e vita che torna, come sempre. In piu' il cristallo
-- ti galleggia sopra la testa e tre schegge gli girano attorno mentre la barra si riempie: "CARICA!".
-- Al cento per cento le schegge volano a piantarsi attorno al nemico e si collegano con tre raggi a
-- triangolo (il cerchio e' l'avviso): "CIRCUITO CHIUSO!". Poi il cristallo grande piomba al centro come
-- una spina nella presa: "SCARICA!", e i fulmini partono da tutte e tre le punte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(180, 80, 255)
	local MAGIC = Color3.fromRGB(120, 230, 255)

	local function charge(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cM = item.colors[2] or MAGIC
		local c = G.fxColor(item.fx, cV)
		local L = 3.2
		local gem = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = cV, neon = true, transp = 0.15, life = L })
		local shards = {}
		for i = 1, 3 do
			shards[i] = { p = S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = cM, neon = true, life = L }), mode = "orbit", pos = nil }
		end
		local st = { gpos = nil, free = false }
		S.loop(function(dt, t)
			if not (gem.Parent and u.root) then
				return false
			end
			local head = G.pos(u) + UP * 5.5
			if not st.free then
				st.gpos = head + UP * math.sin(t * 4) * 0.3
			end
			gem.CFrame = CFrame.new(st.gpos) * CFrame.Angles(math.pi / 4, t * 3, math.pi / 4)
			for i = 1, 3 do
				local s = shards[i]
				if s.mode == "orbit" then
					local a = t * 6 + i * math.pi * 2 / 3
					s.p.CFrame = CFrame.new(head + Vector3.new(math.cos(a) * 2.2, math.sin(t * 5 + i) * 0.4, math.sin(a) * 2.2)) * CFrame.Angles(0, -a, 0.4)
				elseif s.pos then
					s.p.CFrame = CFrame.new(s.pos) * CFrame.Angles(0, t * 4, 0)
				end
			end
			return u.alive or t < L
		end, L)
		S.show("meter", u.model, { tx = "CARICA", c = cV, c2 = cM, dur = 0.8 })
		G.after(0.9, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			S.say(u.model, "CIRCUITO CHIUSO!", cM, 0.9)
			S.warn(P, 5, 1.1, c)
			local pts = {}
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3 + 0.3
				pts[i] = S.ground(P + Vector3.new(math.cos(a) * 5, 0, math.sin(a) * 5)) + UP * 0.9
				local s = shards[i]
				s.mode = "fly"
				S.fly(s.p, s.p.Position, pts[i], 0.35, 3, function()
					s.mode = "stuck"
					s.pos = pts[i]
					S.fx("thud", { pos = pts[i], r = 1 })
				end)
			end
			G.after(0.4, function()
				for i = 1, 3 do
					local a, b = pts[i], pts[i % 3 + 1]
					S.part({ size = Vector3.new(0.25, 0.25, (b - a).Magnitude), color = cM, neon = true, transp = 0.2, life = 0.9, cf = CFrame.lookAt((a + b) / 2, b) })
				end
				S.show("label", P + UP * 6, { tx = "CIRCUITO CHIUSO!", c = cM, size = 1 })
			end, "cristallo triangolo")
			G.after(0.75, function()
				st.free = true
				local g0 = st.gpos
				S.anim(0.35, function(a)
					st.gpos = g0:Lerp(P + UP * 1.2, a * a) + UP * 6 * a * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SCARICA!", c = cV, size = 1.4 })
					for i = 1, 3 do
						S.fx("bolt", { c = cM, from = pts[i] + UP, to = P + UP * 1.5 })
					end
					S.show("ring", P, { c = cV, r = 6 })
					S.hit(u, P, 5, 11 * k, { knock = 26, up = 12, stun = 0.4, fx = item.fx, bag = bag })
					S.fade(gem, 0.35)
					for i = 1, 3 do
						S.fade(shards[i].p, 0.35)
					end
				end)
			end, "cristallo scarica")
		end, "cristallo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			charge(ps, item)
		end,
	}
end
