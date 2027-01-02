-- GULASCH (stella T, aura): lo spezzatino alla paprika che ti scalda e ti fa la pelle dura resta. In piu'
-- accanto al nemico compare una pentola di gulasch che sobbolle piano piano: "SOBBOLLE PIANO...". Dal
-- coperchio esce un nastro di vapore tiepido che gli gira attorno come una sciarpa (il cerchio avvisa):
-- "CHE TEPORE...", e lui si appisola. Poi il coperchio comincia a ballare, "TIC TIC TIC!", finche' salta via
-- girando: "PRONTO!", e lo sbuffo di vapore (calduccio, mai bollente) lo spinge lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POT = Color3.fromRGB(60, 60, 70)
	local STEW = Color3.fromRGB(150, 50, 30)
	local STEAM = Color3.fromRGB(255, 230, 210)
	local NS = 6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		-- tiepido, non scotta: niente fuoco dalla voce stessa
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local cS = item.colors[1] or STEW
		local cP = item.colors[2] or POT
		local c = G.fxColor(fx, Color3.fromRGB(255, 170, 110))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 4.5)
		local L = 3.1
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3.4, 3.4), color = cP, mat = "Metal", life = L, cf = CFrame.new(B + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2) })
		local stew = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = cS, life = L, cf = CFrame.new(B + UP * 2.55) * CFrame.Angles(0, 0, math.pi / 2) })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.7, 3.7), color = cP, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(120, 80, 50), life = L })
		local puffs = {}
		for i = 1, NS do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = STEAM, transp = 1, life = L })
		end
		-- rat = ballo del coperchio, lp = posizione del coperchio (nil = sulla pentola), sc = sciarpa di vapore (0..1)
		local st = { rat = 0.03, lp = nil, spin = 0, sc = -1 }
		S.loop(function(dt, t)
			if not lid.Parent then
				return false
			end
			local lcf
			if st.lp then
				lcf = CFrame.new(st.lp) * CFrame.Angles(st.spin, st.spin * 0.5, math.pi / 2)
			else
				lcf = CFrame.new(B + UP * (2.85 + math.abs(math.sin(t * 25)) * st.rat * 6)) * CFrame.Angles(math.sin(t * 31) * st.rat, 0, math.pi / 2)
			end
			lid.CFrame = lcf
			knob.CFrame = lcf * CFrame.new(0.4, 0, 0)
			for i = 1, NS do
				local p = puffs[i]
				local a = st.sc - (i - 1) * 0.08
				if a <= 0 then
					p.Transparency = 1
				else
					a = math.min(1, a)
					local an = t * 3 + i * 1.05
					local ring = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.2 + UP * (1.5 + i * 0.4)
					p.CFrame = CFrame.new((B + UP * 3.2):Lerp(ring, a))
					p.Transparency = 0.35
				end
			end
			return u.alive
		end, L)
		S.say(B + UP * 5, "SOBBOLLE PIANO...", cS, 0.7)
		S.seq({
			{ 0.3, function()
				S.anim(0.6, function(a)
					st.sc = a * 1.4
				end)
				S.warn(P, 3.4, 0.8, c)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "CHE TEPORE...", STEAM, 0.7)
				S.show("glyphs", P + UP * 3, { tx = "Z", c = STEAM, n = 4, mode = "rise" })
				local _, list = S.hit(u, P, 3.4, 4 * k, { knock = 0, fx = fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 0.9, 1, u)
				end
			end },
			{ 1.4, function()
				st.rat = 0.12
				S.show("label", B + UP * 6, { tx = "TIC TIC TIC!", c = cP, size = 0.9 })
				S.warn(B, 7, 0.7, c)
			end },
			{ 2.1, function()
				st.sc = -1
				st.rat = 0
				local from = B + UP * 3
				S.anim(0.6, function(a)
					st.lp = from + UP * 9 * S.ease.out(a) - side * 6 * a
					st.spin = a * 12
				end)
				if not u.alive then
					return
				end
				S.show("label", B + UP * 7, { tx = "PRONTO!", c = cS, size = 1.3 })
				S.show("smoke", B + UP * 3, { c = STEAM, c2 = Color3.fromRGB(255, 200, 150), n = 12, r = 4 })
				S.show("ring", B + UP, { c = STEAM, r = 7, n = 2 })
				S.hit(u, B, 7, 7 * k, { knock = 30, up = 8, fx = fx, bag = bag })
			end },
			{ 2.4, function()
				S.say(B + UP * 4, "CALDUCCIO, NON SCOTTA!", cS, 0.6)
			end },
			{ 2.7, function()
				S.fade(body, 0.35)
				S.fade(stew, 0.35)
				S.fade(lid, 0.35)
				S.fade(knob, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "gulasch")
		end,
	}
end
