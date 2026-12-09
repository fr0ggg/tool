-- RACCOGLITORE (stella R, shield): il faldone di pratiche che ti fa da muro resta. In piu' dal faldone saltano
-- fuori i suoi due ANELLI di metallo, giganti: si piantano aperti attorno al nemico (il cerchio e' l'avviso) e
-- "CLAC!" si chiudono, archiviandolo come un foglio bucato. Poi i divisori colorati "A-F", "G-N" e "O-Z" girano
-- sugli anelli come pagine sfogliate e gli passano sopra, "FLAP! FLAP! FLAP!". Per finire la levetta scatta,
-- "SPROING!": gli anelli si spalancano di colpo e lo sparano fuori dal faldone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local TABS = { Color3.fromRGB(240, 90, 90), Color3.fromRGB(90, 200, 120), Color3.fromRGB(90, 150, 240) }
	local NAMES = { "A-F", "G-N", "O-Z" }
	local R = 3

	local function file(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 35)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = STEEL
		local cB = item.colors[1] or Color3.fromRGB(40, 70, 160)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local C0 = P + UP * (R + 0.2)
		local L = 3.1
		-- due anelli (sfalsati lungo "side"), ognuno fatto da due meta' di tre pezzi
		local segs = {}
		for ring = 1, 2 do
			for half = 1, 2 do
				for j = 1, 3 do
					segs[#segs + 1] = {
						ring = ring, s = (half == 1) and -1 or 1, th = math.rad(-60 + (j - 1) * 60),
						p = S.part({ size = Vector3.new(0.45, 0.45, R * 1.08), color = cS, mat = "Metal", life = L }),
					}
				end
			end
		end
		local tabs = {}
		for i = 1, 3 do
			tabs[i] = S.part({ size = Vector3.new(0.15, 4.4, 4.6), color = TABS[i], transp = 1, life = L })
		end
		local spine = S.part({ size = Vector3.new(0.6, 0.6, 4.6), color = cB, life = L })
		local st = { open = 1.25, y = -7, flip = { -1, -1, -1 } }
		S.loop(function()
			if not spine.Parent then
				return false
			end
			local C = C0 + UP * st.y
			local B = C - UP * R
			spine.CFrame = CFrame.lookAt(B, B + side)
			for i = 1, #segs do
				local g = segs[i]
				local off = side * ((g.ring == 1) and -1.4 or 1.4)
				local Cr = C + off
				local Br = B + off
				local p = Cr + (d * (math.cos(g.th) * g.s) + UP * math.sin(g.th)) * R
				local tan = (d * (-math.sin(g.th) * g.s) + UP * math.cos(g.th))
				local rot = CFrame.new(Br) * CFrame.fromAxisAngle(UP:Cross(d) * g.s, st.open) * CFrame.new(-Br)
				g.p.CFrame = rot * CFrame.lookAt(p, p + tan)
			end
			local T = C + UP * R
			for i = 1, 3 do
				local f = st.flip[i]
				if f >= 0 then
					local ps2 = f * math.pi
					local dv = -d * math.cos(ps2) - UP * math.sin(ps2) * 0.85
					local mid = T + dv * 2.3
					tabs[i].CFrame = CFrame.lookAt(mid, mid + dv, side)
					tabs[i].Transparency = 0
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -7 + 7 * S.ease.out(a)
		end)
		S.say(P + UP * 8.5, "DA ARCHIVIARE!", cB, 0.7)
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.8, function()
				S.anim(0.12, function(a)
					st.open = 1.25 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "CLAC!", c = cS, size = 1.1 })
					S.hit(u, P, 3, 4 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				end)
				S.warn(P, 3, 1.1, c)
			end },
			{ 1.05, function()
				for i = 1, 3 do
					G.after((i - 1) * 0.25, function()
						S.anim(0.3, function(a)
							st.flip[i] = a
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 7 + side * (i - 2) * 1.5, { tx = NAMES[i], c = TABS[i], size = 0.8 })
							S.hit(u, P, 3, 2 * k, { knock = 1, fx = item.fx, bag = bag })
						end)
					end, "raccoglitore divisore")
				end
			end },
			{ 1.95, function()
				S.say(P + UP * 8.5, "LEVETTA...", cB, 0.6)
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.open = 1.7 * a
				end)
				S.show("label", P + UP * 8, { tx = "SPROING!", c = cB, size = 1.3 })
				S.fx("pop", { c = cS, pos = P + UP * 2, r = 3.6 })
				S.hit(u, P, 3.6, 7 * k, { knock = 26, up = 12, fx = item.fx, bag = bag })
				for i = 1, #segs do
					S.fade(segs[i].p, 0.35)
				end
				for i = 1, 3 do
					S.fade(tabs[i], 0.35)
				end
				S.fade(spine, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				file(ps, item)
			end, "raccoglitore")
		end,
	}
end
