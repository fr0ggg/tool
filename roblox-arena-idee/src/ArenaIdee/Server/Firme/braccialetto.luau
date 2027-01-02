-- BRACCIALETTO (stella L, buff): ti rigeneri come sempre. In piu' il braccialetto ti gira sopra la testa
-- tintinnando, "DIN DIN!", e i ciondoli saltano giu' uno alla volta: stellina, quadrifoglio, cuoricino e
-- campanella. Fanno due saltelli in fila fino al nemico (il cerchio e' l'avviso) e gli atterrano in testa,
-- "DIN!". Il cuoricino invece torna da te e ti cura. La campanella arriva per ultima: "DLIN-DLON!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NR = 8
	local CHARMS = {
		{ tx = "DIN!", c = Color3.fromRGB(255, 220, 60), shape = "Block", dmg = 4 },
		{ tx = "DIN!", c = Color3.fromRGB(80, 200, 90), shape = "Ball", dmg = 4 },
		{ tx = "CUORE!", c = Color3.fromRGB(255, 90, 140), shape = "Ball", heal = true },
		{ tx = "DLIN-DLON!", c = Color3.fromRGB(240, 190, 70), shape = "Cylinder", dmg = 8 },
	}

	local function jingle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(210, 210, 220)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(245, 200, 70))
		local T = 3.4
		local ring = {}
		for i = 1, NR do
			ring[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cR, mat = "Metal", life = T })
		end
		local ch = {}
		for i = 1, #CHARMS do
			local s = (i == 4) and 1.3 or 1
			ch[i] = { p = S.part({ shape = CHARMS[i].shape ~= "Block" and CHARMS[i].shape or nil, size = Vector3.new(s, s, s),
				color = CHARMS[i].c, neon = i ~= 4, mat = "Metal", life = T }), free = false }
		end
		local st = { spin = 0, r = 1.8 }
		S.loop(function(dt, t)
			if not (ring[1].Parent and u.alive and u.root) then
				return false
			end
			st.spin = st.spin + dt * 3
			local C = u.root.Position + UP * 5.5
			for i = 1, NR do
				local a = st.spin + i * 2 * math.pi / NR
				ring[i].CFrame = CFrame.new(C + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r)
			end
			for i = 1, #ch do
				if not ch[i].free and ch[i].p.Parent then
					local a = st.spin + i * math.pi / 2
					local q = C + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r - UP * (1 + 0.2 * math.sin(t * 12 + i))
					ch[i].p.CFrame = CFrame.new(q) * CFrame.Angles(0, a, math.pi / 4)
				end
			end
			return t < T - 0.05
		end, T)
		S.say(u.model, "DIN DIN!", c, 0.7)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		G.after(0.4, function()
			S.warn(P, 4, 1.7, c)
		end, "braccialetto avviso")
		for i = 1, #ch do
			G.after(0.5 + (i - 1) * 0.3, function()
				local cc = ch[i]
				if not (cc.p.Parent and u.alive) then
					return
				end
				cc.free = true
				local info = CHARMS[i]
				local A = cc.p.Position
				local M = A:Lerp(P + UP, 0.5) + UP * 0.5
				S.fly(cc.p, A, M, 0.35, 3, function()
					S.fly(cc.p, M, P + UP * 1.2, 0.35, 3, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * (5 + i * 0.6), { tx = info.tx, c = info.c, size = (i == 4) and 1.3 or 0.8 })
						if info.heal then
							S.show("sparkle", P + UP * 2, { c = info.c, n = 5 })
							S.fly(cc.p, P + UP * 1.2, G.pos(u) + UP * 2, 0.45, 5, function()
								if u.alive then
									G.heal(u, 6 * math.min(k, 1.5), u)
									S.show("glyphs", u, { tx = "♥", c = info.c, n = 4 })
								end
								S.remove(cc.p)
							end)
							return
						end
						if i == 4 then
							S.show("ring", P + UP * 2, { c = info.c, r = 6 })
							S.hit(u, P, 4, info.dmg * k, { knock = 16, up = 10, stun = 0.4, fx = item.fx, bag = bag })
						else
							S.show("sparkle", P + UP * 2, { c = info.c, n = 4 })
							S.hit(u, P, 4, info.dmg * k, { knock = 6, fx = item.fx, bag = bag })
						end
						S.fade(cc.p, 0.3)
					end)
				end)
			end, "braccialetto ciondolo")
		end
		G.after(2.8, function()
			for i = 1, NR do
				if ring[i].Parent then
					S.fade(ring[i], 0.3)
				end
			end
		end, "braccialetto fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				jingle(ps, item)
			end, "braccialetto")
		end,
	}
end
