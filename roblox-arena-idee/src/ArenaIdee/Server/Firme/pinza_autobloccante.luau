-- PINZA AUTOBLOCCANTE (stella Q, summon): la pinza corre da sola e si aggancia come sempre. Ogni tanto
-- pero' spunta un RUBINETTO con un tubo da giardino che arriva fino ai piedi del nemico. La pinza ci salta
-- sopra e lo strozza, "CLAC! CHIUSO!": dietro di lei il tubo si gonfia come un pallone, sempre di piu',
-- mentre dalla lancia davanti al nemico esce solo un "plic..." e lui la guarda: "?" (il cerchio avvisa).
-- Poi la pinza fa scattare la levetta, "TLIC!", e tutta l'acqua trattenuta esce in un colpo: "SPLAAASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOSE = Color3.fromRGB(60, 170, 70)
	local BRASS = Color3.fromRGB(215, 175, 70)
	local TAPC = Color3.fromRGB(220, 50, 50)
	local WATER = Color3.fromRGB(110, 190, 255)
	local ROT = CFrame.Angles(0, math.pi / 2, 0)
	local N = 7

	local function tube(a, b, color, th, life)
		local len = (b - a).Magnitude
		return S.part({ shape = "Cylinder", size = Vector3.new(len + 0.2, th, th), color = color, life = life, cf = CFrame.lookAt((a + b) / 2, b) * ROT })
	end

	local function hose(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(40, 90, 200)
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 2.6)
		local M = G.pos(me)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(M, T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local TAP = S.ground(M - d * 2.5 + side * 1.8)
		local C = S.ground(M + d * 1.2) + UP * 0.35
		local NZ = S.ground(T - d * 2.4) + UP * 0.35
		-- il rubinetto: palo e manopola rossa
		S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = Color3.fromRGB(150, 150, 160), life = L, cf = CFrame.new(TAP + UP * 1.1) })
		local knob = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = TAPC, life = L })
		-- il tubo: dal rubinetto alla pinza, poi a serpentina fino alla lancia
		local pts = { TAP + UP * 0.35, C }
		for i = 1, N - 1 do
			local f = i / (N - 1)
			pts[#pts + 1] = C:Lerp(NZ, f) + side * (math.sin(f * math.pi * 2) * 0.8 * (1 - f))
		end
		for i = 1, #pts - 1 do
			tube(pts[i], pts[i + 1], HOSE, 0.6, L)
		end
		tube(NZ - d * 0.2, NZ + d * 0.9, BRASS, 0.8, L)
		local bulge = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = HOSE, life = L })
		local BP = (TAP + C) / 2 + UP * 0.35
		local st = { tw = 0, b = 0.7 }
		S.loop(function(dt, tt)
			if not bulge.Parent then
				return false
			end
			knob.CFrame = CFrame.new(TAP + UP * 2.3) * CFrame.Angles(0, st.tw, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local w = 1 + math.sin(tt * 25) * 0.04 * st.b
			bulge.Size = Vector3.new(st.b * 1.2 * w, st.b / w, st.b * w)
			bulge.CFrame = CFrame.lookAt(BP + UP * (st.b * 0.35), BP + UP * (st.b * 0.35) + (C - TAP))
			return true
		end, L)
		S.anim(0.3, function(a)
			st.tw = a * math.pi * 2
		end)
		S.say(TAP + UP * 4, "ACQUA!", WATER, 0.5)
		S.seq({
			{ 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la pinza strozza il tubo
				me.facing = side
				S.show("label", C + UP * 4, { tx = "CLAC! CHIUSO!", c = cB, size = 0.9 })
				S.fx("thud", { pos = C, r = 1.5 })
				S.anim(1.25, function(a)
					st.b = 0.7 + 2.8 * a * a
				end)
			end },
			{ 0.75, function()
				S.show("label", BP + UP * 4, { tx = "GNNNN...", c = HOSE, size = 0.7 })
				local drip = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = WATER, life = 0.5 })
				S.fly(drip, NZ + d * 1, NZ + d * 1.3 - UP * 0.35, 0.35, 0, function()
					S.remove(drip)
				end)
				S.show("label", NZ + UP * 2.5, { tx = "plic...", c = WATER, size = 0.6 })
			end },
			{ 1.05, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				S.show("glyphs", T + UP * 5, { tx = "?", c = Color3.new(1, 1, 1), n = 2, mode = "rise" })
				S.warn(T, 3.6, 0.85, c)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la levetta scatta: tutta l'acqua esce in un colpo
				S.say(model, "TLIC!", cB, 0.4)
				local b0 = st.b
				S.anim(0.15, function(a)
					st.b = b0 + (0.7 - b0) * a
				end)
				local ja, jb = NZ + d * 0.9, T + d * 4 + UP * 0.8
				local jet = S.part({ shape = "Cylinder", size = Vector3.new((jb - ja).Magnitude, 1.6, 1.6), color = WATER, neon = true, transp = 0.3, life = 0.5, cf = CFrame.lookAt((ja + jb) / 2, jb) * ROT })
				S.fade(jet, 0.45)
				S.show("label", T + UP * 6, { tx = "SPLAAASH!", c = WATER, size = 1.4 })
				S.show("props", T + UP * 1.5, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 10, size = 0.4 })
				S.hit(me, T, 3.6, 9 * k, { knock = 26, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.35, function()
				S.fade(bulge, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.6,
				fn = function(me, t)
					return hose(me, t, rec)
				end,
			}
		end,
	}
end
