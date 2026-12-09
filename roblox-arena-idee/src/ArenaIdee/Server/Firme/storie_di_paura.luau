-- STORIE DI PAURA (stella P, aura): la torcia sotto il mento che fa tremare e confonde resta. In piu' tu
-- racconti "C'ERA UNA VOLTA... UNA NOTTE BUIA BUIA..." e alle spalle del nemico cresce un'OMBRA enorme con
-- le orecchie a punta e gli occhi gialli (il cerchio e' l'avviso): "BUUUH!", lui sobbalza tutto confuso.
-- Poi la torcia la illumina... e l'ombra si rimpicciolisce: era solo un PULCINO! "PIO?". Il pulcino gli
-- salta sui piedi e lo becca due volte, "PIC! PIC!", poi saluta: "FINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(20, 18, 30)
	local YEL = Color3.fromRGB(255, 220, 70)
	local BEAK = Color3.fromRGB(255, 140, 40)

	local function story(ps, item)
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
		local cT = item.colors[2] or YEL
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 90, 220))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local S0 = P + d * 3
		local torch = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.5, 0.5), color = item.colors[1] or DARK, life = L })
		local glow = S.part({ size = Vector3.new(0.8, 3, 0.8), color = cT, neon = true, transp = 0.6, life = L })
		local body = S.part({ size = Vector3.new(3, 1, 0.2), color = DARK, transp = 0.15, life = L })
		local earL = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 1), color = DARK, transp = 0.15, life = L })
		local earR = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 1), color = DARK, transp = 0.15, life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cT, neon = true, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cT, neon = true, life = L })
		local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.4), color = BEAK, transp = 1, life = L })
		local st = { h = 0.5, w = 1, chick = false, pos = S0, hop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local me = G.pos(u)
			local tc = CFrame.lookAt(me + UP * 1.6 + d * 0.8, me + UP * 4 + d * 0.8)
			torch.CFrame = tc * CFrame.Angles(0, math.pi / 2, 0)
			glow.CFrame = CFrame.new(me + UP * 3 + d * 0.8)
			local h, w = st.h, st.w
			local base = st.pos + UP * st.hop
			local f = S.face(base, -d) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.05)
			body.Size = Vector3.new(w * 3, h, st.chick and w * 3 or 0.2)
			body.CFrame = f * CFrame.new(0, h / 2, 0)
			earL.Size = Vector3.new(0.2, h * 0.3, w)
			earR.Size = earL.Size
			earL.CFrame = f * CFrame.new(-w * 0.9, h + h * 0.15, 0) * CFrame.Angles(0, math.pi / 2, 0)
			earR.CFrame = f * CFrame.new(w * 0.9, h + h * 0.15, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			local es = math.max(0.25, w * 0.5)
			eyeL.Size = Vector3.new(es, es, es)
			eyeR.Size = eyeL.Size
			eyeL.CFrame = f * CFrame.new(-w * 0.6, h * 0.75, -w * (st.chick and 1.5 or 0.2))
			eyeR.CFrame = f * CFrame.new(w * 0.6, h * 0.75, -w * (st.chick and 1.5 or 0.2))
			beak.CFrame = f * CFrame.new(0, h * 0.5, -w * 1.6) * CFrame.Angles(math.pi / 2, 0, 0)
			return u.alive
		end, L)
		S.say(G.pos(u) + UP * 5, "C'ERA UNA VOLTA... UNA NOTTE BUIA BUIA...", cT, 1)
		S.anim(0.8, function(a)
			st.h = 0.5 + 9 * S.ease.out(a)
			st.w = 1 + 1.4 * S.ease.out(a)
		end)
		S.warn(P, 5, 0.9, c)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", S0 + UP * 11, { tx = "BUUUH!", c = c, size = 1.5 })
				S.show("shake", P, { r = 12, size = 0.4 })
				local _, list = S.hit(u, P, 5, 5 * k, { knock = 18, fx = item.fx, bag = bag })
				for n = 1, #list do
					S.status(list[n].u, "confuse", 1.5)
				end
			end },
			{ 1.4, function()
				S.show("beamto", S0 + UP * 3, { c = cT })
				S.show("spot", S0, { c = cT })
				S.anim(0.4, function(a)
					st.h = 9.5 - 8.3 * a
					st.w = 2.4 - 1.95 * a
				end, function()
					st.chick = true
					for _, p in ipairs({ body, earL, earR }) do
						p.Color = YEL
						p.Transparency = 0
					end
					for _, p in ipairs({ eyeL, eyeR }) do
						p.Color = DARK
						p.Material = Enum.Material.SmoothPlastic
					end
					beak.Transparency = 0
					S.say(S0 + UP * 3, "PIO?", YEL, 0.6)
				end)
			end },
			{ 2.0, function()
				S.warn(P, 3, 0.6, YEL)
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(P + d * 1, a)
					st.hop = math.sin(a * math.pi) * 1.5
				end)
			end },
		})
		for i = 1, 2 do
			G.after(2.5 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				st.hop = 0.6
				G.after(0.1, function()
					st.hop = 0
				end, "paura becco")
				S.show("label", P + UP * (4 + i), { tx = "PIC!", c = BEAK, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 5, fx = item.fx, bag = bag })
			end, "paura pic")
		end
		G.after(3.2, function()
			S.say(st.pos + UP * 2.5, "FINE!", YEL, 0.5)
			S.show("sparkle", st.pos + UP, { c = YEL, n = 6 })
			for _, p in ipairs({ torch, glow, body, earL, earR, eyeL, eyeR, beak }) do
				S.fade(p, 0.3)
			end
		end, "paura fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				story(ps, item)
			end, "storie_di_paura")
		end,
	}
end
