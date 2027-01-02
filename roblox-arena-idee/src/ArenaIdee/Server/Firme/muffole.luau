-- MUFFOLE (stella L, melee): gli schiaffetti a raffica con le manopole restano. Al primo colpo e poi ogni
-- sei, sopra il nemico cala una MANOPOLA di lana gigante che vuole giocare: "SASSO, CARTA, FORBICI!".
-- "SASSO!": un pugnetto morbido in testa. "CARTA!": si stende e lo schiaffeggia di piatto. "FORBICI...?":
-- si sforza, trema, il pollice si agita... "NON HO LE DITA!". Allora si gonfia e cala lo SCHIAFFONE DI LANA.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 45)
	local WOOL = Color3.fromRGB(245, 245, 240)
	local SIDE = CFrame.Angles(0, math.pi / 2, 0)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WOOL
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local function lock()
			if e.alive then
				P = S.ground(G.pos(e))
			end
		end
		local L = 3.4
		local body = S.part({ size = Vector3.new(2.4, 3.6, 1.2), color = cR, mat = "Fabric", life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.4, 2.4), color = cR, mat = "Fabric", life = L })
		local thumb = S.part({ size = Vector3.new(0.8, 1.6, 0.9), color = cR, mat = "Fabric", life = L })
		local cuff = S.part({ size = Vector3.new(2.8, 1, 1.6), color = cW, mat = "Fabric", life = L })
		local st = { y = 14, flat = 0, s = 1, wob = 0, th = 0.4 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local s = st.s
			local C = P + UP * st.y
			local f = CFrame.lookAt(C, C + d) * CFrame.Angles(st.flat * math.pi / 2, 0, 0)
				* CFrame.Angles(0, 0, math.sin(t * 40) * 0.15 * st.wob)
			body.Size = Vector3.new(2.4, 3.6, 1.2) * s
			body.CFrame = f * CFrame.new(0, -0.6 * s, 0)
			tip.Size = Vector3.new(1.2, 2.4, 2.4) * s
			tip.CFrame = f * CFrame.new(0, -2.4 * s, 0) * SIDE
			thumb.Size = Vector3.new(0.8, 1.6, 0.9) * s
			thumb.CFrame = f * CFrame.new(1.5 * s, -0.4 * s, 0) * CFrame.Angles(0, 0, st.th + math.sin(t * 30) * 0.5 * st.wob)
			cuff.Size = Vector3.new(2.8, 1, 1.6) * s
			cuff.CFrame = f * CFrame.new(0, 1.6 * s, 0)
			return true
		end, L)
		S.anim(0.25, function(a)
			st.y = 14 - 6 * S.ease.out(a)
		end)
		S.say(P + UP * 11, "SASSO, CARTA, FORBICI!", c, 1)
		S.warn(P, 4, 0.7, c)
		local function bonk(txt, dmg, opts, col)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = txt, c = col or c, size = 1 })
			S.fx("thud", { pos = P, r = 3 })
			opts.fx = item.fx
			opts.bag = w
			S.hit(u, P, 4, dmg * k, opts)
		end
		S.seq({
			{ 0.25, function()
				st.th = 0
				S.anim(0.45, function(a)
					st.y = 8 - 4.6 * a * a
				end)
			end },
			{ 0.7, function()
				bonk("SASSO!", 2.5, { knock = 6, stun = 0.25 })
				S.anim(0.2, function(a)
					st.y = 3.4 + 4 * a
				end)
			end },
			{ 0.8, function()
				lock()
				S.warn(P, 4, 0.65, c)
				st.th = 0.4
				S.anim(0.65, function(a)
					st.flat = S.ease.out(math.min(1, a * 2))
					st.y = 7.4 - 6.2 * a * a
				end)
			end },
			{ 1.45, function()
				bonk("CARTA!", 3, { knock = 12 })
				S.show("smoke", P + UP, { c = cW, n = 5 })
			end },
			{ 1.55, function()
				S.anim(0.35, function(a)
					st.flat = 1 - a
					st.y = 1.2 + 7 * a
				end)
				S.say(P + UP * 12, "FORBICI...?", c, 0.5)
			end },
			{ 1.9, function()
				st.wob = 1
				st.th = 1.2
				S.show("glyphs", P + UP * 10, { tx = "?", c = cW, n = 3 })
			end },
			{ 2.1, function()
				st.wob = 0
				lock()
				S.say(P + UP * 13, "NON HO LE DITA!", cW, 0.8)
				S.warn(P, 5, 0.65, Color3.fromRGB(255, 230, 90))
				S.anim(0.65, function(a)
					st.s = 1 + 0.7 * S.ease.back(a)
					st.flat = S.ease.out(math.min(1, a * 2.5))
					st.y = 8 - 6.6 * a * a
				end)
			end },
			{ 2.75, function()
				bonk("SCHIAFFONE DI LANA!", 6, { knock = 14, up = 18, stun = 0.5 }, Color3.fromRGB(255, 230, 90))
				S.show("confetti", P + UP * 2, { c = cR, c2 = cW, n = 14 })
				S.shake(P, 1)
			end },
			{ 3, function()
				S.fade(body, 0.35)
				S.fade(tip, 0.35)
				S.fade(thumb, 0.35)
				S.fade(cuff, 0.35)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() - (w.muffT or -10) < 3.5 then
				return
			end
			w.muffT = G.now()
			play(ps, item, w)
		end,
	}
end
