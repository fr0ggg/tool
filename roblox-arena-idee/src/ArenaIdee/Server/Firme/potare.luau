-- POTARE (stella T, melee): zac zac zac, le tre sforbiciate larghe restano. Al primo colpo e poi ogni quattro
-- accanto al nemico spunta un CESPUGLIO tutto arruffato: "CHE ZAZZERA!". Le cesoie volanti gli girano attorno,
-- "ZAC! ZAC! ZAC!", tra una pioggia di foglioline, e il cespuglio esce potato a forma di STIVALE di siepe, con
-- tanto di tacco. Lo stivale carica la gamba all'indietro (il cerchio e' l'avviso) e "CALCIO DI SIEPE!": lo
-- spedisce via. Le cesoie fanno l'ultimo ritocco e si complimentano da sole: "TAGLIO PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HEDGE = Color3.fromRGB(60, 140, 55)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local RED = Color3.fromRGB(210, 45, 40)

	local function prune(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = HEDGE:Lerp(item.colors[2] or HEDGE, 0.2)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = d:Cross(UP).Unit
		local H = P - side * 5
		local L = 3.2
		local bush = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = cH, mat = "Grass", life = L, cf = CFrame.new(H + UP * 3) })
		local leg = S.part({ size = Vector3.new(1.8, 4, 1.8), color = cH, mat = "Grass", transp = 1, life = L })
		local foot = S.part({ size = Vector3.new(1.9, 1.5, 3.4), color = cH, mat = "Grass", transp = 1, life = L })
		local heel = S.part({ size = Vector3.new(1.2, 0.8, 1), color = cH:Lerp(Color3.new(0, 0, 0), 0.25), mat = "Grass", transp = 1, life = L })
		local bladeA = S.part({ size = Vector3.new(0.2, 0.3, 2.4), color = STEEL, mat = "Metal", life = L })
		local bladeB = S.part({ size = Vector3.new(0.2, 0.3, 2.4), color = STEEL, mat = "Metal", life = L })
		local grip = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, life = L })
		-- sw = gamba avanti/indietro, boot = quanto e' uscito lo stivale, orb = cesoie in giro, snip = apertura
		local st = { sw = 0, boot = 0, orb = 0, snip = 0, sh = 1 }
		local hip = H + UP * 5.6
		S.loop(function(dt, t)
			if st.done or not bush.Parent then
				return false
			end
			local base = S.face(hip, side) * CFrame.Angles(st.sw, 0, 0)
			leg.CFrame = base * CFrame.new(0, -2, 0)
			foot.CFrame = base * CFrame.new(0, -4.6, -0.8)
			heel.CFrame = base * CFrame.new(0, -5.5, 0.6)
			for _, p in ipairs({ leg, foot, heel }) do
				p.Transparency = 1 - st.boot
			end
			bush.Transparency = st.boot
			local a = st.orb
			local sp = H + Vector3.new(math.cos(a), 0, math.sin(a)) * 4 + UP * (3 + math.sin(a * 2) * 1.5)
			local sc = CFrame.lookAt(sp, H + UP * 3)
			local open = 0.35 * math.abs(math.sin(st.snip))
			bladeA.CFrame = sc * CFrame.Angles(0, open, 0) * CFrame.new(0, 0, -0.9)
			bladeB.CFrame = sc * CFrame.Angles(0, -open, 0) * CFrame.new(0, 0, -0.9)
			grip.CFrame = sc * CFrame.new(0, 0, 0.5)
			for _, p in ipairs({ bladeA, bladeB, grip }) do
				p.Transparency = 1 - st.sh
			end
			return true
		end, L)
		S.say(bush, "CHE ZAZZERA!", cH, 0.6)
		S.anim(1.0, function(a)
			st.orb = a * math.pi * 4
			st.snip = a * 30
			st.boot = math.max(0, (a - 0.2) / 0.8)
		end)
		for i = 1, 3 do
			G.after(0.15 + i * 0.25, function()
				S.show("label", H + UP * (6 + i * 0.4), { tx = "ZAC!", c = STEEL, size = 0.6 + i * 0.1 })
				S.show("props", H + UP * 3, { c = cH, c2 = cH:Lerp(Color3.new(1, 1, 0.6), 0.3), n = 6, mode = "wedge" })
			end, "potare zac")
		end
		local T
		S.seq({
			{ 1.1, function()
				if not (u.alive and e.alive) then
					return
				end
				S.say(foot, "UNO STIVALE!", cH, 0.5)
				T = S.ground(G.pos(e))
				S.warn(T, 3.4, 0.7, c)
				S.anim(0.55, function(a)
					st.sw = -0.9 * S.ease.out(a)
				end)
			end },
			{ 1.8, function()
				if not (u.alive and T) then
					return
				end
				S.anim(0.14, function(a)
					st.sw = -0.9 + 2.1 * a
				end)
				S.show("label", T + UP * 6, { tx = "CALCIO DI SIEPE!", c = cH, size = 1.2 })
				S.show("props", T + UP * 2, { c = cH, n = 8, mode = "wedge" })
				S.hit(u, T - side * 2.2, 4.4, 9 * k, { knock = 34, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.sw = 1.2 * (1 - a)
					st.orb = math.pi * 4 + a * math.pi
					st.snip = a * 12
				end)
				S.say(grip, "TAGLIO PERFETTO!", cR, 0.7)
			end },
			{ 2.75, function()
				st.done = true
				for _, p in ipairs({ bush, leg, foot, heel, bladeA, bladeB, grip }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				prune(ps, item)
			end, "potare")
		end,
	}
end
