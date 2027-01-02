-- SPERANZA (stella K, potere): tu e gli amici vicini rigenerate vita piano, come sempre. In piu' sotto il
-- nemico compare una lastra di cemento grigio con una crepa, e dalla crepa spunta un FIORELLINO testardo:
-- "UNGH... UNGH!" spinge, la lastra salta (cerchio d'avviso) e lui grida "NON MOLLO!". Alla terza spinta la
-- lastra va in quattro pezzi e il fiore sboccia enorme: "SBOCCIATO!", e il nemico vola via. "CE L'HO FATTA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 150, 155)
	local CRACK = Color3.fromRGB(60, 60, 65)
	local STEM = Color3.fromRGB(70, 180, 70)
	local SUN = Color3.fromRGB(255, 215, 60)

	local function bloom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(110, 190, 255)
		local cW = item.colors[2] or Color3.fromRGB(250, 250, 255)
		local c = G.fxColor(item.fx, cP)
		S.say(u.model, "NON MOLLARE!", cP, 0.9)
		G.after(0.25, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local face = S.face(P, d)
			local L = 3.3
			-- la lastra: quattro quarti (cosi' poi si spacca), e la crepa a zig-zag
			local slabs = {}
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 1 or -1
				local sz = (i > 2) and 1 or -1
				slabs[i] = { p = S.part({ size = Vector3.new(3.4, 0.5, 3.4), color = STONE, mat = "Slate", life = L }), off = Vector3.new(sx * 1.75, 0.25, sz * 1.75) }
			end
			local cracks = {}
			for i = 1, 3 do
				cracks[i] = S.part({ size = Vector3.new(0.25, 0.1, 2.4), color = CRACK, life = 1.9,
					cf = face * CFrame.new((i - 2) * 0.9, 0.55, (i - 2) * 1.6) * CFrame.Angles(0, (i % 2 == 0) and 0.7 or -0.7, 0) })
			end
			local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.35, 0.35), color = STEM, life = L })
			local head = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SUN, life = L })
			local petals = {}
			for i = 1, 6 do
				petals[i] = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = (i % 2 == 0) and cW or cP, transp = 1, life = L })
			end
			-- st.h = altezza del fiore, st.bloom = petali aperti, st.jump = salto della lastra
			local st = { h = 0.4, bloom = 0, jump = 0, split = 0 }
			S.loop(function(dt, t)
				if not stem.Parent then
					return false
				end
				for i = 1, 4 do
					local s = slabs[i]
					local out = s.off * (1 + st.split * 2.5)
					s.p.CFrame = face * CFrame.new(out + UP * (st.jump + st.split * 3 * math.sin(math.min(1, st.split) * math.pi))) * CFrame.Angles(st.split * 1.2 * (s.off.Z > 0 and 1 or -1), 0, 0)
				end
				local sway = math.sin(t * 4) * 0.08
				local base = face * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, sway)
				stem.Size = Vector3.new(st.h, 0.35 + st.bloom * 0.25, 0.35 + st.bloom * 0.25)
				stem.CFrame = base * CFrame.new(0, st.h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local top = base * CFrame.new(0, st.h, 0)
				local hs = 0.5 + st.bloom * 1.6
				head.Size = Vector3.new(hs, hs, hs)
				head.CFrame = top
				for i = 1, #petals do
					local a = i * math.pi / 3 + t * 0.6
					local ps2 = 0.1 + st.bloom * 1.9
					petals[i].Size = Vector3.new(ps2, ps2 * 0.6, ps2)
					petals[i].CFrame = top * CFrame.new(math.cos(a) * st.bloom * 1.9, 0, math.sin(a) * st.bloom * 1.9)
				end
				return t < L
			end, L)
			S.warn(P, 3.5, 0.8, c)
			S.say(P + UP * 2.5, "UNGH...", STEM, 0.6)
			local function push(big)
				S.anim(0.3, function(a)
					st.jump = math.sin(a * math.pi) * (big and 1.4 or 0.8)
				end)
				S.shake(P, big and 0.6 or 0.3)
			end
			S.seq({
				{ 0.3, function()
					S.anim(0.5, function(a)
						st.h = 0.4 + 0.9 * a
					end)
				end },
				{ 0.85, function()
					if not u.alive then
						return
					end
					push(false)
					S.show("label", P + UP * 4, { tx = "UNGH!", c = STEM, size = 0.9 })
					S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 8, stun = 0.4, fx = item.fx, bag = bag })
				end },
				{ 1.05, function()
					S.say(head, "NON MOLLO!", STEM, 0.8)
					S.warn(P, 4.5, 0.8, c)
				end },
				{ 1.4, function()
					push(true)
				end },
				{ 1.85, function()
					if not u.alive then
						return
					end
					for i = 1, #cracks do
						S.remove(cracks[i])
					end
					S.anim(0.5, function(a)
						st.split = a
					end)
					S.anim(0.35, function(a)
						local b = S.ease.back(a)
						st.h = 1.3 + 4.2 * b
						st.bloom = b
					end)
					for i = 1, #petals do
						petals[i].Transparency = 0
					end
					S.show("label", P + UP * 8, { tx = "SBOCCIATO!", c = cP, size = 1.3 })
					S.show("confetti", P + UP * 5, { c = cP, c2 = SUN, n = 14 })
					S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 30, fx = item.fx, bag = bag })
				end },
				{ 2.3, function()
					for i = 1, 4 do
						S.fade(slabs[i].p, 0.4)
					end
					S.say(head, "CE L'HO FATTA!", SUN, 0.9)
					S.show("sparkle", head, { c = SUN, n = 10 })
				end },
				{ 2.9, function()
					S.fade(stem, 0.35)
					S.fade(head, 0.35)
					for i = 1, #petals do
						S.fade(petals[i], 0.35)
					end
				end },
			})
		end, "speranza")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bloom(ps, item)
		end,
	}
end
