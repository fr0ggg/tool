-- SORRISO DA EROE (stella Q, aura): "TING!" il tuo sorriso abbaglia e fa innamorare, come sempre. In piu' sopra
-- di te compare un SORRISONE gigante di denti bianchissimi che gira come la luce di un faro: un fascio
-- luminoso spazza il campo (il cerchio sotto il nemico e' l'avviso) e chi ci finisce dentro resta abbagliato
-- con i cuoricini. Poi il dente piu' lucido salta via dal sorriso, fa le capriole e gli cade in testa: "TING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local GUM = Color3.fromRGB(255, 120, 150)
	local BEAM = Color3.fromRGB(255, 250, 200)
	local TEETH = 6

	local function smile(ps, item)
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
		local cW = item.colors[1] or WHITE
		local cL = item.colors[2] or BEAM
		local c = G.fxColor(item.fx, GUM)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local teeth = {}
		for i = 1, TEETH do
			teeth[i] = S.part({ size = Vector3.new(0.7, 0.9, 0.4), color = cW, mat = "Glass", life = L })
		end
		local gum = S.part({ size = Vector3.new(4.8, 0.45, 0.35), color = GUM, life = L })
		local lip = S.part({ size = Vector3.new(4.2, 0.35, 0.35), color = GUM, life = L })
		local beam = S.part({ size = Vector3.new(1.4, 0.6, 1), color = cL, neon = true, transp = 1, life = L })
		local C = G.pos(u) + UP * 7
		local base = G.flatDir(C, P)
		if base.Magnitude < 0.1 then
			base = Vector3.new(0, 0, -1)
		end
		local baseAng = math.atan2(base.X, base.Z)
		local st = { ang = baseAng - 2.2, scale = 0, beamT = 1, gone = false }
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(C.X, 0, C.Z)).Magnitude
		S.loop(function(dt, t)
			if not gum.Parent then
				return false
			end
			C = G.pos(u) + UP * 7
			local fd = Vector3.new(math.sin(st.ang), 0, math.cos(st.ang))
			local F = CFrame.lookAt(C, C + fd)
			local s = st.scale
			for i = 1, TEETH do
				if not (st.gone and i == 3) then
					local x = (i - 3.5) * 0.75
					teeth[i].Size = Vector3.new(0.7, 0.9, 0.4) * math.max(0.05, s)
					teeth[i].CFrame = F * CFrame.new(x * s, 0.12 * x * x * s, 0)
				end
			end
			gum.Size = Vector3.new(4.8, 0.45, 0.35) * math.max(0.05, s)
			gum.CFrame = F * CFrame.new(0, (0.55 + 0.4) * s, 0.1)
			lip.Size = Vector3.new(4.2, 0.35, 0.35) * math.max(0.05, s)
			lip.CFrame = F * CFrame.new(0, -0.65 * s, 0.1)
			local Q = C + fd * dist + UP * (P.Y + 1.5 - C.Y)
			local len = (Q - C).Magnitude
			beam.Size = Vector3.new(1.4, 0.6, len)
			beam.CFrame = CFrame.lookAt(C, Q) * CFrame.new(0, 0, -len / 2)
			beam.Transparency = st.beamT
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.scale = S.ease.back(a)
		end)
		S.say(C + UP * 2.5, "SORRISONE!", cW, 0.7)
		S.show("sparkle", C, { c = cL, n = 8 })
		S.warn(P, 4, 0.95, c)
		S.seq({
			-- il faro gira verso il nemico
			{ 0.25, function()
				S.anim(0.9, function(a)
					st.ang = baseAng - 2.2 + 2.2 * S.ease.inOut(a)
					st.beamT = 0.75 - 0.35 * a
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				st.beamT = 0.1
				S.show("label", P + UP * 6, { tx = "ABBAGLIATO!", c = cL, size = 1.2 })
				S.show("flash", P, { c = WHITE, r = 10 })
				S.show("glyphs", P + UP * 4, { tx = "♥", c = c, n = 8, mode = "orbit" })
				local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "charm", 1.4)
				end
				S.anim(0.5, function(a)
					st.ang = baseAng + 1.2 * a
					st.beamT = 0.1 + 0.9 * a
				end)
			end },
			-- il dente piu' lucido salta via
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.gone = true
				local tooth = teeth[3]
				S.say(tooth, "TING!", cL, 0.5)
				S.warn(P, 3, 0.8, c)
				tooth.Size = Vector3.new(1.4, 1.8, 0.8)
				S.fly(tooth, tooth.Position, P + UP * 1, 0.75, 9, nil, 3)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TING!", c = cW, size = 1.5 })
				S.show("sparkle", P + UP * 2, { c = cL, n = 14 })
				S.hit(u, P, 3, 6 * k, { knock = 10, up = 12, fx = item.fx, bag = bag })
				S.fade(teeth[3], 0.4)
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.scale = 1 - a
				end)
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
				smile(ps, item)
			end, "sorriso_smagliante")
		end,
	}
end
