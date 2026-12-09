-- ASPARAGO (stella Q, strike): gli asparagi spuntano dal terreno tutti insieme a punta in su, come sempre.
-- In piu' attorno al nemico ne spunta un cerchio di otto: "UN BEL MAZZETTO!". Si piegano verso di lui come
-- una capanna e un ELASTICO rosso gigante gli si stringe attorno: "ZAC!", legato come al mercato (il cerchio
-- e' l'avviso). L'elastico trema sempre piu' teso, "TWAAANG...", finche' salta via: "BOING!", gli asparagi
-- si riaprono di scatto e lo sparano fuori dal mazzetto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 165, 70)
	local LILAC = Color3.fromRGB(170, 120, 190)
	local BAND = Color3.fromRGB(225, 60, 55)
	local NS, R0, LEN, HB = 8, 3.6, 6, 2.6

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cT = item.colors[2] or LILAC
			local c = G.fxColor(item.fx, cT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.3
				local N, stalk, tip, band = {}, {}, {}, {}
				for i = 1, NS do
					local a = i * 2 * math.pi / NS
					N[i] = Vector3.new(math.cos(a), 0, math.sin(a))
					stalk[i] = S.part({ shape = "Cylinder", color = cG, life = L })
					tip[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 1.4), color = cT, life = L })
					band[i] = S.part({ shape = "Cylinder", color = BAND, transp = 1, life = L })
				end
				local st = { up = 0, lean = 0, bandR = 6, shiver = 0, band = false }
				S.loop(function(dt, t)
					if not stalk[1].Parent then
						return false
					end
					local sink = UP * (-LEN * (1 - st.up))
					for i = 1, NS do
						local a = P + N[i] * R0 + sink
						local b = a + (UP * math.cos(st.lean) - N[i] * math.sin(st.lean)) * LEN
						bar(stalk[i], a, b, 0.55)
						tip[i].CFrame = CFrame.lookAt(b, b + (b - a))
					end
					if st.band then
						local r = st.bandR + math.sin(t * 40) * 0.12 * st.shiver
						for i = 1, NS do
							local j = (i % NS) + 1
							local h = UP * (HB + math.sin(t * 30 + i) * 0.1 * st.shiver)
							bar(band[i], P + N[i] * r + h, P + N[j] * r + h, 0.35)
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, R0, 0.8, c)
				S.say(P + UP * 8, "UN BEL MAZZETTO!", cG, 0.7)
				S.fx("spikes", { c = cG, pos = P, r = R0 })
				S.anim(0.35, function(a)
					st.up = S.ease.back(a)
				end)
				S.seq({
					{ 0.4, function()
						S.anim(0.35, function(a)
							st.lean = 0.42 * S.ease.out(a)
						end)
						st.band = true
						for i = 1, NS do
							band[i].Transparency = 0
						end
						local fit = R0 - HB * math.tan(0.42)
						S.anim(0.4, function(a)
							st.bandR = 6 + (fit + 0.3 - 6) * a
						end)
					end },
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ZAC!", c = BAND, size = 1.2 })
						S.hit(u, P, R0, 6 * k, { stun = 1.1, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						S.say(P + UP * 8, "TWAAANG...", BAND, 0.7)
						S.warn(P, 7, 0.7, c)
						S.anim(0.7, function(a)
							st.shiver = 3 * a
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shiver = 0
						S.anim(0.3, function(a)
							st.bandR = 2 + 12 * a
							st.lean = 0.42 - 0.9 * S.ease.out(a)
						end)
						for i = 1, NS do
							S.fade(band[i], 0.3)
						end
						S.show("label", P + UP * 8, { tx = "BOING!", c = cT, size = 1.4 })
						S.fx("pulse", { c = c, pos = P, r = 7 })
						S.hit(u, P, 7, 7 * k, { knock = 20, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.75, function()
						for i = 1, NS do
							S.fade(stalk[i], 0.4)
							S.fade(tip[i], 0.4)
						end
					end },
				})
			end, "asparago")
		end,
	}
end
