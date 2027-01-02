-- CURCUMA (stella T, beam): il raggio giallo dorato resta. Al primo colpo e poi ogni quattro, accanto al
-- nemico salta fuori una RADICE DI CURCUMA tutta bitorzoluta che si scrolla come un cagnolino bagnato,
-- "SCROLLA SCROLLA!". La polvere d'oro si posa sotto il nemico e disegna un SOLE: prima il tondo, poi i
-- raggi uno alla volta (il disegno e' l'avviso). Al disegno si aprono due occhi, "BUONGIORNO!", e il sole
-- si stacca da terra e lo lancia in alto; poi i raggi schizzano via tutt'intorno in scintille dorate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROOT = Color3.fromRGB(190, 120, 60)
	local GOLD = Color3.fromRGB(255, 195, 30)
	local DARK = Color3.fromRGB(90, 55, 20)
	local NR = 8

	local function sun(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P - d * 5 + side * 2)
		local L = 3
		local roots = {}
		for i = 1, 3 do
			roots[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 2.6 - i * 0.4), color = ROOT, life = L })
		end
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = cG, neon = true, transp = 0.3, life = L })
		local rays = {}
		for i = 1, NR do
			rays[i] = S.part({ size = Vector3.new(0.7, 0.15, 2), color = cG, neon = true, transp = 1, life = L })
		end
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = DARK, transp = 1, life = L })
		end
		-- sh = scrollata, R = raggio del tondo, lift = quanto si e' alzato il sole, fly = raggi che schizzano via
		local st = { sh = 0, R = 0, lift = 0, fly = 0, hop = 0 }
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		S.loop(function(dt, tt)
			if not disc.Parent then
				return false
			end
			local wig = math.sin(tt * 30) * 0.5 * st.sh
			local base = CFrame.new(B + UP * (1 + st.hop)) * CFrame.Angles(0, wig, wig * 0.6)
			roots[1].CFrame = base
			roots[2].CFrame = base * CFrame.new(0.4, 0.5, 1.2) * CFrame.Angles(0.5, 0, 0)
			roots[3].CFrame = base * CFrame.new(-0.4, 0.3, -1.2) * CFrame.Angles(-0.6, 0, 0)
			local C = P + UP * (0.15 + st.lift)
			disc.Size = Vector3.new(0.15, st.R * 2 + 0.1, st.R * 2 + 0.1)
			disc.CFrame = CFrame.new(C) * flat
			for i = 1, NR do
				local an = i * math.pi * 2 / NR + st.lift * 0.3
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				local r = 4.2 + 1 + st.fly * 7
				rays[i].CFrame = CFrame.lookAt(C + o * r + UP * st.fly * 2, C + o * (r + 1))
			end
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				eyes[i].CFrame = CFrame.new(C + UP * 0.1 + side * sg * 1.3 - d * 0.8) * flat
			end
			return u.alive
		end, L)
		S.say(B + UP * 4, "SCROLLA SCROLLA!", ROOT, 0.8)
		S.anim(0.5, function(a)
			st.sh = math.sin(a * math.pi)
		end)
		for i = 0, 2 do
			G.after(i * 0.15, function()
				S.show("smoke", B + UP * 2, { c = cG, n = 3 })
			end, "curcuma polvere")
		end
		S.warn(P, 5.2, 1.1, c)
		S.seq({
			{ 0.3, function()
				S.anim(0.3, function(a)
					st.R = 4.2 * S.ease.out(a)
				end)
			end },
			{ 0.55, function()
				for i = 1, NR do
					G.after((i - 1) * 0.05, function()
						if rays[i].Parent then
							rays[i].Transparency = 0.2
						end
					end, "curcuma raggio")
				end
			end },
			{ 1.0, function()
				for i = 1, 2 do
					eyes[i].Transparency = 0
					S.anim(0.12, function(a)
						eyes[i].Size = Vector3.new(0.2, 1.2 * a, 1.2)
					end)
				end
				S.say(P + UP * 5, "BUONGIORNO!", cG, 0.7)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.flash(P + UP, cG, 6)
				S.hit(u, P, 5.2, 8 * k, { knock = 4, up = 24, slow = 1.5, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.lift = 5 * S.ease.out(a)
				end)
				S.warn(P, 8.5, 0.6, c)
				S.anim(0.3, function(a)
					st.hop = math.sin(a * math.pi) * 1.5
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("sparkle", P + UP * 3, { c = cG, n = 14 })
				S.anim(0.35, function(a)
					st.fly = S.ease.out(a)
				end)
				S.hit(u, P, 8.5, 4 * k, { knock = 20, up = 4, fx = item.fx, bag = w })
			end },
			{ 2.2, function()
				S.fade(disc, 0.3)
				for i = 1, NR do
					S.fade(rays[i], 0.3)
				end
				for i = 1, 3 do
					S.fade(roots[i], 0.3)
				end
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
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
			sun(ps, item, w)
		end,
	}
end
