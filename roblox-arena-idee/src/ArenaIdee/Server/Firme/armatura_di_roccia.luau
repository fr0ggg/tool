-- ARMATURA DI ROCCIA (stella M, buff): ti copri di sassi, prendi meta' danno e picchi piu' forte, come
-- sempre. In piu' quattro sassi dell'armatura volano sopra di te e diventano un PUGNO DI PIETRA gigante
-- che sfida il nemico a SASSO, CARTA, FORBICE! Sopra di lui compare una forbice enorme (cerchio = avviso).
-- Il pugno conta "SASSO... CARTA... FORBICE!" e... "SASSO BATTE FORBICE!": piomba giu' e la schiaccia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 125, 115)
	local DARK = Color3.fromRGB(95, 85, 75)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(230, 60, 60)

	local function sfida(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STONE
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.6
		local F0 = O + UP * 9 + side * 2
		local palm = S.part({ size = Vector3.new(2.8, 2.6, 2.4), color = cS, mat = "Slate", life = L })
		local thumb = S.part({ size = Vector3.new(0.9, 0.9, 1.8), color = cS, mat = "Slate", life = L })
		local cuff = S.part({ size = Vector3.new(2.2, 1.2, 2.2), color = cD, mat = "Slate", life = L })
		palm.Transparency = 1
		thumb.Transparency = 1
		cuff.Transparency = 1
		-- i sassi dell'armatura volano a formare il pugno
		for i = 1, 4 do
			local r = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cD, mat = "Slate", life = 0.5 })
			local a = i * math.pi / 2
			S.fly(r, G.pos(u) + Vector3.new(math.cos(a), 1, math.sin(a)) * 1.5, F0, 0.35, 2)
		end
		local st = { pos = F0, bob = 0, roll = 0 }
		S.loop(function()
			if not palm.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos + UP * st.bob, st.pos + UP * st.bob + d) * CFrame.Angles(st.roll, 0, 0)
			palm.CFrame = cf
			thumb.CFrame = cf * CFrame.new(-1.1, 0.3, -1.1)
			cuff.CFrame = cf * CFrame.new(0, 0, 1.6)
			return true
		end, L)
		-- la forbice sopra il nemico
		local C = P + UP * 7
		local sc = {}
		for i = 1, 2 do
			sc[i] = S.part({ size = Vector3.new(0.6, 0.3, 5), color = STEEL, mat = "Metal", life = 2 })
			sc[i + 2] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 0.4), color = RED, life = 2 })
		end
		local so = { open = 0.5, drop = 0, fly = 0 }
		S.loop(function(dt, t)
			if not sc[1].Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local a = so.open + so.fly
				local bd = -UP * math.cos(a) + side * s * math.sin(a)
				local hub = C - UP * so.drop + side * s * so.fly * 3
				sc[i].CFrame = CFrame.lookAt(hub + bd * 1.6, hub + bd * 4, d)
				sc[i + 2].CFrame = CFrame.lookAt(hub - bd * 1.5, hub - bd * 1.5 + d)
			end
			return true
		end, 2)
		S.say(C + UP * 3, "CIC CIAC!", STEEL, 0.6)
		S.anim(0.9, function(a)
			so.open = 0.3 + math.abs(math.sin(a * math.pi * 3)) * 0.4
		end)
		S.warn(P, 3.8, 1.45, c)
		local words = { "SASSO...", "CARTA...", "FORBICE!" }
		S.seq({
			{ 0.35, function()
				palm.Transparency = 0
				thumb.Transparency = 0
				cuff.Transparency = 0
				S.show("label", F0 + UP * 2, { tx = "TIC TIC TIC", c = cS, size = 0.7 })
				for i = 1, 3 do
					G.after((i - 1) * 0.33, function()
						if not u.alive then
							return
						end
						S.say(palm, words[i], (i == 3) and c or cS, 0.32)
						S.anim(0.3, function(a)
							st.bob = math.sin(a * math.pi) * 1.4
						end)
					end, "armatura di roccia conta")
				end
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", F0 + UP * 3, { tx = "SASSO BATTE FORBICE!", c = c, size = 1.1 })
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(P + UP * 2, a * a) + UP * (4 * a * (1 - a) * 5)
					st.roll = -a * 1.2
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.fx("quake", { pos = P, r = 5 })
				S.shake(P, 0.5)
				S.show("label", P + UP * 6, { tx = "STONK!", c = cS, size = 1.4 })
				S.hit(u, P, 3.8, 10 * k, { knock = 22, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					so.fly = a * 1.3
					so.drop = a * 4
				end)
				S.fade(sc[1], 0.4)
				S.fade(sc[2], 0.4)
				S.fade(sc[3], 0.4)
				S.fade(sc[4], 0.4)
			end },
			{ 2.2, function()
				S.fade(palm, 0.35)
				S.fade(thumb, 0.35)
				S.fade(cuff, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				sfida(ps, item)
			end, "armatura di roccia")
		end,
	}
end
