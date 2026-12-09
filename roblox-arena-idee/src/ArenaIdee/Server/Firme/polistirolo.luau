-- POLISTIROLO (stella S, shield): la cupola leggerissima che si sbriciola ma ti salva resta. In piu' accanto
-- al nemico si alzano due BLOCCHI DI POLISTIROLO che galleggiano nell'aria e si strofinano tra loro: quel
-- cigolio che fa venire i brividi, "SCRIII! SCRIII!" (l'anello rosso avvisa): chi lo sente si blocca tutto
-- infreddolito, "BRRR!". Alla fine i blocchi volano sopra di lui e si sbriciolano in una nevicata di
-- PALLINE DA IMBALLAGGIO che scende piano piano e lo rallenta: "POLISTIRO-NEVE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local CREAM = Color3.fromRGB(240, 230, 200)

	local function squeak(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cC = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4
		local L = 3.8
		local blkA = S.part({ size = Vector3.new(2.4, 5, 4), color = cW, mat = "Pebble", life = L })
		local blkB = S.part({ size = Vector3.new(2.4, 5, 4), color = cC, mat = "Pebble", life = L })
		local nuts = {}
		for i = 1, 8 do
			nuts[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.45, 0.45), color = (i % 2 == 0) and cW or cC, transp = 1, life = L })
		end
		-- rise = escono da terra, rub = strofinata su e giu', fly = volo sopra il nemico (0..1)
		local st = { rise = 0, rub = false, rubT = 0, fly = 0, snow = -1 }
		S.loop(function(dt, t)
			if not blkA.Parent then
				return false
			end
			if st.rub then
				st.rubT = st.rubT + dt * 22
			end
			local bob = math.sin(t * 3) * 0.4
			local base = Q + UP * (-3 + 6.2 * st.rise + bob)
			local top = P + UP * 8
			local ca = base + side * 1.2 + d * 0.3
			local cb = base - side * 1.2 + UP * (math.sin(st.rubT) * 1.2)
			ca = ca:Lerp(top + side * 1.2, st.fly)
			cb = cb:Lerp(top - side * 1.2, st.fly)
			blkA.CFrame = CFrame.lookAt(ca, ca + d) * CFrame.Angles(0, 0, math.sin(t * 2) * 0.08)
			blkB.CFrame = CFrame.lookAt(cb, cb + d) * CFrame.Angles(0, 0, -math.sin(t * 2) * 0.08)
			if st.snow >= 0 then
				st.snow = st.snow + dt
				for i = 1, 8 do
					local a = i * 0.785 + st.snow * 0.8
					local rr = 1 + (i % 3) * 1.1
					local y = math.max(0.3, 7 - st.snow * 2.4 - (i % 4) * 0.6)
					local p = P + Vector3.new(math.cos(a) * rr, y, math.sin(a) * rr)
					nuts[i].CFrame = CFrame.new(p) * CFrame.Angles(st.snow * 3 + i, i, 0)
				end
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end, function()
			S.say(Q + UP * 6, "PRONTI A RABBRIVIDIRE?", cW, 0.8)
		end)
		local function rub(t0, dmg, stun, txt)
			G.after(t0 - 0.6, function()
				S.warn(Q, 7.5, 0.6, c)
				st.rub = true
			end, "polistirolo avviso")
			G.after(t0, function()
				S.show("label", Q + UP * 6, { tx = txt, c = c, size = 1 })
				S.show("ring", Q + UP * 2, { c = cW, r = 8 })
				if u.alive then
					local n, list = S.hit(u, Q, 7.5, dmg, { knock = 3, stun = stun, fx = item.fx, bag = bag })
					if n and n > 0 then
						S.show("glyphs", P + UP * 4, { tx = "BRRR", c = Color3.fromRGB(160, 210, 255), n = 4 })
					end
				end
			end, "polistirolo scriii")
		end
		rub(1.0, 4 * k, 0.4, "SCRIII!")
		rub(1.7, 5 * k, 0.6, "SCRIII! SCRIII!")
		S.seq({
			{ 1.75, function()
				st.rub = false
				S.say(Q + UP * 6, "TROPPO CIGOLIO... MI SBRICIOLO!", cC, 0.8)
				S.anim(0.4, function(a)
					st.fly = S.ease.inOut(a)
				end)
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.6, function()
				S.fade(blkA, 0.15)
				S.fade(blkB, 0.15)
				S.show("props", P + UP * 6, { c = cW, c2 = cC, n = 18, r = 6, size = 0.5, mode = "cyl" })
				for i = 1, 8 do
					nuts[i].Transparency = 0
				end
				st.snow = 0
				S.say(P + UP * 8, "POLISTIRO-NEVE!", cW, 0.9)
				if u.alive then
					S.hit(u, P, 4.5, 6 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = bag })
				end
			end },
			{ 3.4, function()
				for i = 1, 8 do
					S.fade(nuts[i], 0.3)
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
			G.after(0.15, function()
				squeak(ps, item)
			end, "polistirolo")
		end,
	}
end
