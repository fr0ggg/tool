-- SETE (stella R, beam): hai cosi' sete che succhi la vita ai nemici con la cannuccia, come sempre. Al primo
-- colpo e poi ogni tre, accanto al nemico spunta un FIORONE tutto APPASSITO, con la testa ciondoloni sopra
-- di lui e i petali grigi: "SETE...". Le radici bevono dal terreno a grandi sorsi, "GLU! GLU!", e ogni
-- sorso tira il nemico verso il gambo (i cerchi sono l'avviso). Il fiore si riprende, i petali tornano
-- colorati e... "AAAH, CHE FRESCO!": si raddrizza di scatto come una molla e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 160, 70)
	local DRY = Color3.fromRGB(150, 140, 120)
	local YELLOW = Color3.fromRGB(255, 205, 50)
	local BROWN = Color3.fromRGB(110, 70, 40)
	local NP = 8

	local function droop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.seteT = G.now() + 3.4
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			-- il gambo spunta dietro il nemico e si piega verso di te, sopra la sua testa
			local R = P + d * 3.5
			local L = 3.3
			local seg = {}
			for i = 1, 3 do
				seg[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.7, 0.7), color = GREEN, life = L })
			end
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.6, 2.6), color = BROWN, life = L })
			local pet = {}
			for i = 1, NP do
				pet[i] = S.part({ size = Vector3.new(0.3, 1.6, 0.9), color = DRY, life = L })
			end
			local st = { grow = 0, bend = 2.3, fresh = 0 }
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				local p = R
				local sl = 3 * st.grow
				local dirv = UP
				for i = 1, 3 do
					local phi = st.bend * i / 3 + math.sin(t * 2) * 0.05 * (1 - st.fresh)
					dirv = UP * math.cos(phi) - d * math.sin(phi)
					local mid = p + dirv * sl / 2
					seg[i].Size = Vector3.new(math.max(0.1, sl), 0.7, 0.7)
					seg[i].CFrame = CFrame.lookAt(mid, mid + dirv) * CFrame.Angles(0, math.pi / 2, 0)
					p = p + dirv * sl
				end
				local head = CFrame.lookAt(p, p + dirv) * CFrame.new(0, 0, -0.3)
				disc.CFrame = head * CFrame.Angles(0, math.pi / 2, 0)
				local col = DRY:Lerp(cY, st.fresh)
				for i = 1, NP do
					local a = i * 2 * math.pi / NP
					pet[i].Color = col
					pet[i].CFrame = head * CFrame.Angles(0, 0, a) * CFrame.new(0, 1.9 * math.max(0.2, st.grow), 0) * CFrame.Angles(-(1 - st.fresh) * 0.9, 0, 0)
				end
				return true
			end, L)
			S.anim(0.4, function(a)
				st.grow = S.ease.back(a)
			end)
			S.say(R + UP * 7, "SETE...", DRY, 0.8)
			local sips = { 0.55, 1.15 }
			for i = 1, 2 do
				G.after(sips[i] - 0.5, function()
					S.warn(P, 3.6, 0.5, c)
				end, "sete")
				G.after(sips[i], function()
					if not u.alive then
						return
					end
					S.show("label", R + UP * 3, { tx = "GLU!", c = c, size = 1 })
					S.show("ring", R, { c = c, r = 4 })
					local n, list = S.hit(u, P, 3.6, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
					for j = 1, #list do
						local t = list[j].u
						if t.alive then
							G.knock(t, G.flatDir(G.pos(t), R) * 18 + UP * 4)
						end
					end
					S.anim(0.35, function(a)
						st.fresh = math.min(1, (i - 1 + a) * 0.45)
						st.bend = 2.3 - 0.35 * (i - 1 + a)
					end)
				end, "sete")
			end
			S.seq({
				{ 1.6, function()
					S.say(R + UP * 6, "MMM...", cY, 0.5)
					S.warn(P, 4, 0.75, cY)
					S.anim(0.4, function(a)
						st.fresh = 0.9 + 0.1 * a
					end)
				end },
				{ 2.35, function()
					if not u.alive then
						return
					end
					S.say(R + UP * 9, "AAAH, CHE FRESCO!", cY, 1)
					S.anim(0.25, function(a)
						st.bend = 1.6 * (1 - S.ease.back(a)) - 0.2 * a
					end)
					S.show("sparkle", R + UP * 8, { c = cY, n = 8 })
					S.hit(u, P, 4, 9 * k, { knock = 14, up = 24, fx = item.fx, bag = w })
				end },
				{ 2.9, function()
					for i = 1, 3 do
						S.fade(seg[i], 0.3)
					end
					S.fade(disc, 0.3)
					for i = 1, NP do
						S.fade(pet[i], 0.3)
					end
				end },
			})
		end, "sete")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.seteT or 0) then
				return
			end
			droop(ps, item, w)
		end,
	}
end
