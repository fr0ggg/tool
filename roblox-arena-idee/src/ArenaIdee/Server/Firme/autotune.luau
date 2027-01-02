-- AUTOTUNE (stella K, transform): diventi un robot come sempre. In piu' sopra il nemico compare la sua
-- VOCE: una linea luminosa tutta storta che ondeggia stonata, "UUOOO~". Poi "AUTO-CORREZIONE!": bip, bip,
-- bip, la linea si raddrizza a scatti in una scaletta di gradini perfetti, e a ogni scatto un impulso
-- scende sul cerchio a terra. All'ultimo i gradini piombano giu' tutti insieme: "INTONATO!", e lui resta un
-- attimo congelato, preciso come un metronomo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 170, 255)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local N = 9

	local function tune(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or BLUE)
		local c2 = item.colors[1] or SILVER
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local segs = {}
		for i = 1, N do
			segs[i] = { snap = 0, p = S.part({ size = Vector3.new(1.05, 0.35, 0.35), color = c, neon = true, transp = 1, life = 3.4 }) }
		end
		local st = { show = 0, drop = 0 }
		S.loop(function(dt, t)
			if not segs[1].p.Parent then
				return false
			end
			for i = 1, N do
				local s = segs[i]
				local x = (i - (N + 1) / 2) * 1.05
				local wav = math.sin(t * 7 + i * 0.9) * 1.3 + math.sin(t * 13 + i * 2.1) * 0.4
				local stair = (math.floor((i - 1) / 3) - 1) * 1.1
				local y = 6.5 + wav * (1 - s.snap) + stair * s.snap
				y = y * (1 - st.drop) + 0.4 * st.drop
				local tiltA = math.cos(t * 7 + i * 0.9) * 0.6 * (1 - s.snap)
				s.p.Transparency = 1 - st.show
				s.p.CFrame = CFrame.lookAt(P + side * x + UP * y, P + side * x + UP * y + d) * CFrame.Angles(0, 0, tiltA)
			end
			return true
		end, 3.4)
		S.anim(0.3, function(a)
			st.show = a
		end)
		S.say(P + UP * 9, "UUOOO~", c2, 0.9)
		S.warn(P, 4.5, 1.75, c)
		local function bip(g, at)
			S.seq({ { at, function()
				if not u.alive then
					return
				end
				for i = g * 3 - 2, g * 3 do
					local s = segs[i]
					S.anim(0.08, function(a)
						s.snap = a
					end)
				end
				S.show("label", P + UP * 8.5, { tx = "BIP!", c = c, size = 0.7 })
				S.show("ring", P + UP * 0.3, { c = c, r = 4.5 })
				S.hit(u, P, 4.5, 2.5 * k, { knock = 3, stun = 0.25, fx = item.fx, bag = bag })
			end } })
		end
		S.seq({ { 0.7, function()
			if u.alive then
				S.show("label", P + UP * 10, { tx = "AUTO-CORREZIONE!", c = c2, size = 1 })
			end
		end } })
		bip(1, 1.0)
		bip(2, 1.35)
		bip(3, 1.7)
		S.seq({
			{ 1.6, function()
				S.warn(P, 5, 0.85, c)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.drop = a * a
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "INTONATO!", c = c, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "♪", c = c2, n = 6, mode = "burst" })
				S.shake(P, 0.3)
				S.hit(u, P, 5, 6 * k, { knock = 12, freeze = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, N do
					S.fade(segs[i].p, 0.4)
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
			G.after(0.2, function()
				tune(ps, item)
			end, "autotune")
		end,
	}
end
