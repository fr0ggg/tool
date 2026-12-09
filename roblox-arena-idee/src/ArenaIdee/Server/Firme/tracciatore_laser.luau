-- TRACCIATORE LASER (stella N, beam): la linea rossa dritta che stordisce resta. Al primo colpo e poi ogni
-- terzo accanto a te si pianta la livella laser sul suo paletto: "IN BOLLA!", e una riga rossa perfetta
-- passa sopra la testa del nemico. Una MENSOLA vola ad appoggiarsi proprio sulla riga, "TAC TAC!", dritta
-- come un fuso, e ci atterrano sopra un vaso, i libri e una pianta... la mensola scricchiola (cerchio
-- d'avviso) e "CRACK!", i tasselli cedono: tutto gli crolla in testa, "PATATRAC!". Il laser? Era dritto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 40)
	local RED = Color3.fromRGB(255, 30, 40)
	local WOOD = Color3.fromRGB(170, 120, 70)

	local function shelf(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 60)
		if not (e and u.root) then
			return
		end
		w.laserT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or Color3.fromRGB(30, 30, 35)
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local me = S.ground(G.pos(u))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 6.4
		local L = 3.2
		local dev = me + side * 2.2 + UP * H
		local pole = S.part({ size = Vector3.new(0.25, H, 0.25), color = cB, mat = "Metal", life = L,
			cf = CFrame.new(me + side * 2.2 + UP * (H / 2)) })
		local box = S.part({ size = Vector3.new(1.1, 0.9, 1.1), color = cY, life = L, cf = S.face(dev, d) })
		local lens = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = RED, neon = true, life = L,
			cf = CFrame.new(dev + d * 0.6) })
		-- la riga laser passa sopra la testa del nemico, alla stessa altezza della livella
		local far = P + side * 2.2 + UP * H + d * 10
		local dist = (far - dev).Magnitude
		local beam = S.part({ size = Vector3.new(0.08, 0.08, 0.1), color = RED, neon = true, life = L })
		S.anim(0.3, function(a)
			local len = math.max(0.1, dist * a)
			beam.Size = Vector3.new(0.08, 0.08, len)
			beam.CFrame = CFrame.lookAt(dev + (far - dev).Unit * (len / 2), far)
		end)
		S.say(box, "IN BOLLA!", cY, 0.7)
		-- mensola e oggetti: posizione sulla riga, proprio sopra il nemico
		local S0 = P + UP * (H - 0.1)
		local plank = S.part({ size = Vector3.new(5, 0.4, 1.8), color = WOOD, mat = "Wood", life = L })
		local stuff = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1, 1), color = Color3.fromRGB(80, 140, 220), life = L }), side * 1.6, 1.0 },
			{ S.part({ size = Vector3.new(1.6, 1.4, 0.9), color = Color3.fromRGB(200, 60, 60), life = L }), Vector3.new(), 0.9 },
			{ S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(70, 170, 70), life = L }), -side * 1.6, 0.8 },
		}
		local st = { pp = S0 + UP * 14 - d * 6, sag = 0, n = 0, fall = false }
		S.loop(function()
			if not plank.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pp, st.pp + d) * CFrame.Angles(0, 0, st.sag)
			plank.CFrame = cf
			if not st.fall then
				for i = 1, st.n do
					local s = stuff[i]
					local up = (i == 1) and CFrame.Angles(0, 0, math.pi / 2) or CFrame.new()
					s[1].CFrame = cf * CFrame.new(cf:VectorToObjectSpace(s[2])) * CFrame.new(0, 0.2 + s[3] * 0.6, 0) * up
				end
			end
			return true
		end, L)
		local from = st.pp
		S.seq({
			{ 0.35, function()
				S.anim(0.3, function(a)
					st.pp = from:Lerp(S0, S.ease.out(a))
				end)
			end },
			{ 0.7, function()
				S.show("label", S0 + UP * 2, { tx = "TAC TAC!", c = WOOD, size = 0.8 })
				S.say(S0 + UP * 3, "DRITTA COME UN FUSO!", cY, 0.6)
			end },
			{ 0.85, function() st.n = 1 end },
			{ 1.05, function() st.n = 2; st.sag = 0.03 end },
			{ 1.25, function()
				st.n = 3
				st.sag = 0.07
				S.say(S0 + UP * 2, "CRIC... CRIC...", WOOD, 0.7)
				S.warn(P, 3.5, 0.8, c)
			end },
			{ 2.05, function()
				if not (u.alive and plank.Parent) then
					return
				end
				st.fall = true
				S.show("label", P + UP * 8, { tx = "PATATRAC!", c = cY, size = 1.3 })
				for i = 1, 3 do
					local p = stuff[i][1]
					S.fly(p, p.Position, P + stuff[i][2] * 0.4 + UP * 0.8, 0.25, 0.5)
					S.fade(p, 0.9)
				end
				local p0 = st.pp
				S.anim(0.25, function(a)
					st.pp = p0:Lerp(P + UP * 0.4, a * a)
					st.sag = 0.07 + 0.6 * a
				end)
				S.hit(u, P, 3.5, 9 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
				S.show("props", P + UP, { c = WOOD, n = 6, mode = "cube" })
				S.fx("thud", { pos = P, r = 3.5 })
			end },
			{ 2.45, function()
				S.say(box, "...LEI ERA DRITTA, PERO'.", cY, 0.7)
				S.fade(beam, 0.5)
			end },
			{ 2.8, function()
				S.fade(plank, 0.3)
				S.fade(box, 0.3)
				S.fade(pole, 0.3)
				S.fade(lens, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.laserT or 0) then
				return
			end
			shelf(ps, item, w)
		end,
	}
end
