-- PIROETTA (stella R, melee): la giravolta normale che solleva chi ti sta attorno resta. Al primo colpo e poi
-- ogni tre, accanto a te spunta un BASTONCINO COL NASTRO da ginnastica ritmica che corre dal nemico facendo
-- piroette sulla punta. Li' il nastro gli disegna attorno una spirale che sale e gira sempre piu' in fretta:
-- "UN, DUE, TRE..." (il cerchio e' l'avviso). Poi "PIROETTAAA!": il nastro si srotola di colpo verso l'alto e
-- fa girare il nemico come una trottola, che vola via tutto confuso. Il bastoncino si inchina: "GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local LILAC = Color3.fromRGB(190, 150, 240)
	local N = 12

	local function twirl(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.piT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.22, 0.22), color = cL, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cP, life = L })
		local rib = {}
		for i = 1, N do
			rib[i] = S.part({ size = Vector3.new(0.08, 0.35, 1.4), color = (i % 3 == 0) and cL or cP, neon = (i % 3 ~= 0), life = L })
		end
		-- sp: punta del bastoncino; ang: giro; r: raggio della spirale; lift: salita del nastro; bow: inchino
		local st = { sp = S.ground(G.pos(u) + side * 3), ang = 0, spd = 9, r = 1, top = 1, lift = 0, around = false, bow = 0 }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local base = st.sp + UP * 0.2
			local cf = CFrame.new(base) * CFrame.Angles(0, st.ang, 0) * CFrame.fromAxisAngle(Vector3.new(1, 0, 0), st.bow) * CFrame.new(0, 1.3, 0)
			stick.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			knob.CFrame = cf * CFrame.new(0, 1.35, 0)
			local C = st.around and P or (knob.Position - UP * 1.5)
			for i = 1, N do
				local a = st.ang * 0.8 + i * 0.85
				local h = st.top * (i / N) * 4 + st.lift * i * 0.5
				local rr = st.r + st.lift * i * 0.4
				local p = C + Vector3.new(math.cos(a) * rr, h + 0.3, math.sin(a) * rr)
				local tg = Vector3.new(-math.sin(a), 0.15, math.cos(a))
				rib[i].CFrame = CFrame.lookAt(p, p + tg)
			end
			return u.alive
		end, L)
		S.say(knob, "SI BALLA!", cP, 0.6)
		local from = st.sp
		local to = S.ground(P - d * 4)
		S.anim(0.55, function(a)
			st.sp = from:Lerp(to, a) + UP * (2 * 4 * a * (1 - a))
		end)
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				st.around = true
				st.top = 1.2
				S.warn(P, 3.5, 0.9, c)
				S.say(P + UP * 7, "UN, DUE, TRE...", cL, 0.8)
				S.anim(0.85, function(a)
					st.r = 3.2 - 1 * a
					st.spd = 9 + 18 * a
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PIROETTAAA!", c = c, size = 1.3 })
				S.show("glyphs", P + UP * 4, { tx = "@", c = cP, mode = "spin", n = 5 })
				S.show("confetti", P + UP * 3, { c = cP, c2 = cL, n = 12 })
				local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 12, up = 24, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.anim(0.4, function(a)
					st.lift = a * 3
				end)
				for i = 1, N do
					S.fade(rib[i], 0.45)
				end
			end },
			{ 1.9, function()
				st.spd = 0
				S.anim(0.3, function(a)
					st.bow = 0.6 * math.sin(a * math.pi)
				end)
				S.say(knob, "GRAZIE!", cL, 0.7)
			end },
			{ 2.4, function()
				S.fade(stick, 0.4)
				S.fade(knob, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.piT or 0) then
				return
			end
			twirl(ps, item, w)
		end,
	}
end
