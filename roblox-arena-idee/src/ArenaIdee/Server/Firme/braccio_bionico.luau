-- BRACCIO BIONICO (stella L, melee): i due pugni elettrici restano. Al primo colpo e poi ogni quattro, dietro
-- al nemico sale da terra una MANONA di metallo che gioca con lui a SASSO, CARTA, FORBICI (ogni mossa ha il
-- suo cerchio d'avviso): "SASSO!" si chiude a pugno e martella giu', "CARTA!" si apre e gli molla uno
-- sberlone di piatto, "FORBICI!" si capovolge, due dita lo pizzicano "CIC!" e lo lanciano in aria. "HO VINTO IO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 180, 195)
	local NEON = Color3.fromRGB(60, 170, 255)
	local XS = { -0.9, -0.3, 0.3, 0.9 }

	local function play(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.bionT = G.now() + 3.8
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, item.colors[2] or NEON)
		local L = 3.8
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local arm = S.part({ size = Vector3.new(1.6, 3, 1.4), color = cS, mat = "Metal", life = L })
		local palm = S.part({ size = Vector3.new(2.6, 2.4, 1), color = cS, mat = "Metal", life = L })
		local band = S.part({ size = Vector3.new(2.7, 0.35, 1.1), color = c, neon = true, life = L })
		local thumb = S.part({ size = Vector3.new(0.6, 1.4, 0.6), color = cS, mat = "Metal", life = L })
		local fing = {}
		for i = 1, 4 do
			fing[i] = S.part({ size = Vector3.new(0.5, 1.8, 0.6), color = cS, mat = "Metal", life = L })
		end
		-- curl: 0 = dito dritto, 1 = chiuso; spread = apertura a V (forbici)
		local st = { pos = P + d * 3.5 - UP * 4, face = -d, roll = 0, curl = { 1, 1, 1, 1 }, spread = 0 }
		S.loop(function()
			if not palm.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.Angles(0, 0, st.roll)
			palm.CFrame = cf
			band.CFrame = cf * CFrame.new(0, 1.1, 0)
			arm.CFrame = cf * CFrame.new(0, -2.6, 0)
			thumb.CFrame = cf * CFrame.new(1.5, -0.2, 0) * CFrame.Angles(0, 0, -0.6 + st.curl[1] * 1.2)
			for i = 1, 4 do
				local sp = 0
				if i == 2 then
					sp = st.spread
				elseif i == 3 then
					sp = -st.spread
				end
				fing[i].CFrame = cf * CFrame.new(XS[i], 1.2, 0) * CFrame.Angles(-st.curl[i] * 2.4, 0, sp) * CFrame.new(0, 0.9, 0)
			end
			return true
		end, L)
		local function move(to, t, ease)
			local from = st.pos
			S.anim(t, function(a)
				st.pos = from:Lerp(to, (ease or S.ease.out)(a))
			end)
		end
		local function shape(curl, spread, t)
			local c0 = { st.curl[1], st.curl[2], st.curl[3], st.curl[4] }
			local s0 = st.spread
			S.anim(t or 0.2, function(a)
				for i = 1, 4 do
					st.curl[i] = c0[i] + (curl[i] - c0[i]) * a
				end
				st.spread = s0 + (spread - s0) * a
			end)
		end
		local function ok()
			return u.alive and palm.Parent
		end
		move(P + d * 3.5 + UP * 4, 0.35, S.ease.back)
		S.say(P + UP * 8, "SASSO, CARTA, FORBICI!", c, 1)
		S.seq({
			{ 0.4, function()
				move(P + UP * 7, 0.25)
				S.show("label", P + UP * 10, { tx = "SASSO!", c = c, size = 1 })
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.0, function()
				move(P + UP * 2.2, 0.1, S.ease.lin)
			end },
			{ 1.1, function()
				if not ok() then
					return
				end
				S.fx("thud", { pos = P, r = 3 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.5, 4 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = w })
			end },
			{ 1.25, function()
				st.face = -side
				move(P + side * 6 + UP * 3, 0.25)
				shape({ 0, 0, 0, 0 }, 0.1, 0.2)
				S.show("label", P + UP * 10, { tx = "CARTA!", c = c, size = 1 })
				S.warn(P, 3.5, 0.65, c)
			end },
			{ 1.9, function()
				move(P - side * 1.5 + UP * 3, 0.12, S.ease.lin)
			end },
			{ 2.0, function()
				if not ok() then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAFF!", c = cS, size = 0.8 })
				S.hit(u, P + side * 2, 4, 5 * k, { knock = 18, fx = item.fx, bag = w })
			end },
			{ 2.15, function()
				if not ok() then
					return
				end
				P = S.ground(e.alive and G.pos(e) or P)
				st.face = -d
				S.anim(0.25, function(a)
					st.roll = math.pi * a
				end)
				move(P + UP * 8, 0.25)
				shape({ 1, 0, 0, 1 }, 0.45, 0.2)
				S.show("label", P + UP * 11, { tx = "FORBICI!", c = c, size = 1 })
				S.warn(P, 3.5, 0.65, c)
			end },
			{ 2.65, function()
				move(P + UP * 4.5, 0.12, S.ease.lin)
				shape({ 1, 0, 0, 1 }, 0, 0.12)
			end },
			{ 2.8, function()
				if not ok() then
					return
				end
				S.show("label", P + UP * 7, { tx = "CIC!", c = c, size = 0.9 })
				S.hit(u, P, 3.5, 6 * k, { knock = 8, up = 32, fx = item.fx, bag = w })
			end },
			{ 3.05, function()
				if not ok() then
					return
				end
				S.say(palm, "HO VINTO IO!", c, 0.8)
				S.show("confetti", st.pos, { c = c, c2 = cS, n = 10 })
				move(P + d * 3.5 - UP * 5, 0.5, S.ease.inOut)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bionT or 0) then
				return
			end
			play(ps, item, w)
		end,
	}
end
