-- PAVLOVA (stella K, buff): leggera come una meringa, salti lontanissimo e cadi piano, come sempre. In piu'
-- sopra il nemico galleggia una PAVLOVA-NUVOLA coperta di frutta: si inclina, "OPS!", e fragole e fettine di
-- kiwi rotolano giu' dal bordo nel cerchio, "PLIC PLOC!". Poi la nuvola scende piano piano e lo inghiotte
-- nella meringa soffice, "PUF!", lo porta su leggero leggero... e si sbriciola tutta: "CROC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MERINGUE = Color3.fromRGB(252, 250, 244)
	local KIWI = Color3.fromRGB(130, 200, 70)
	local BLOBS = { Vector3.new(0, 0.6, 0), Vector3.new(1.8, 0, 0.6), Vector3.new(-1.7, 0, -0.5), Vector3.new(0.2, 0.1, -1.8) }

	local function cloud(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or MERINGUE
		local cS = item.colors[2] or Color3.fromRGB(230, 60, 80)
		local c = G.fxColor(item.fx, cS)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local L = 3.5
			local base = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 6, 6), color = cW, life = L })
			local blobs = {}
			for i = 1, #BLOBS do
				blobs[i] = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = cW, life = L })
			end
			local fruit = {}
			for i = 1, 5 do
				local kiwi = (i % 2 == 0)
				fruit[i] = { p = S.part({ shape = kiwi and "Cylinder" or "Ball", size = kiwi and Vector3.new(0.4, 1.5, 1.5) or Vector3.new(1.2, 1.2, 1.2), color = kiwi and KIWI or cS, life = L }), a = i * math.pi * 2 / 5 }
			end
			-- y = altezza della nuvola, g = grandezza, tilt = inclinazione, crumb = sbriciolata (0..1)
			local st = { y = 10, g = 0.1, tilt = 0, crumb = 0 }
			S.loop(function(dt, t)
				if not base.Parent then
					return false
				end
				local cf = CFrame.new(P + UP * (st.y + math.sin(t * 2) * 0.3)) * CFrame.Angles(st.tilt, t * 0.4, 0)
				local g = st.g * (1 - st.crumb * 0.8)
				base.Size = Vector3.new(1.2, 6, 6) * math.max(0.05, g)
				base.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, #BLOBS do
					local s = 2.8 * math.max(0.05, g)
					blobs[i].Size = Vector3.new(s, s, s)
					blobs[i].CFrame = cf * CFrame.new(BLOBS[i] * g * (1 + st.crumb * 1.5) + UP * 0.9 * g)
				end
				for i = 1, 5 do
					local f = fruit[i]
					if not f.free then
						f.p.CFrame = cf * CFrame.new(math.cos(f.a) * 1.8 * st.g, 2.2 * st.g, math.sin(f.a) * 1.8 * st.g)
					end
				end
				return t < L - 0.05
			end, L)
			S.anim(0.4, function(a)
				st.g = 0.1 + 0.9 * S.ease.back(a)
			end)
			S.say(P + UP * 13, "LEGGERA LEGGERA...", cW, 0.9)
			S.warn(P, 5, 1.2, c)
			S.seq({
				{ 0.45, function()
					S.say(base, "OPS!", cS, 0.4)
					S.anim(0.25, function(a)
						st.tilt = 0.35 * a
					end)
					for i = 1, 5 do
						local f = fruit[i]
						G.after(0.1 + i * 0.07, function()
							if not f.p.Parent then
								return
							end
							f.free = true
							local from = f.p.Position
							local to = P + Vector3.new(math.cos(f.a * 1.7), 0, math.sin(f.a * 1.7)) * (1 + i * 0.6) + UP * 0.6
							S.fly(f.p, from, to, 0.3, 1.5)
						end, "pavlova frutta")
					end
				end },
				{ 1.05, function()
					if u.alive then
						S.show("label", P + UP * 6, { tx = "PLIC PLOC!", c = cS, size = 1.1 })
						S.hit(u, P, 5, 3 * k, { knock = 6, fx = item.fx, bag = bag })
					end
					S.anim(0.2, function(a)
						st.tilt = 0.35 * (1 - a)
					end)
				end },
				{ 1.1, function()
					S.warn(P, 4, 0.75, cW)
					S.say(base, "SCENDO...", cW, 0.5)
					S.anim(0.5, function(a)
						st.y = 10 - 7.5 * S.ease.inOut(a)
					end)
				end },
				{ 1.65, function()
					if u.alive then
						S.show("label", P + UP * 6, { tx = "PUF!", c = cW, size = 1.1 })
						local _, list = S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 0.9)
						end
					end
					S.anim(0.6, function(a)
						st.y = 2.5 + 3.5 * S.ease.out(a)
					end)
					S.warn(P, 5, 0.75, cS)
				end },
				{ 2.25, function()
					S.anim(0.3, function(a)
						st.crumb = a
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "CROC!", c = cS, size = 1.3 })
					S.show("props", P + UP * 6, { c = cW, n = 10, mode = "cube", dur = 0.7 })
					S.hit(u, P + UP * 2, 5, 5 * k, { knock = 16, fx = item.fx, bag = bag })
				end },
				{ 2.55, function()
					S.fade(base, 0.25)
					for i = 1, #BLOBS do
						S.fade(blobs[i], 0.25)
					end
					for i = 1, 5 do
						S.fade(fruit[i].p, 0.25)
					end
				end },
			})
		end, "pavlova")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cloud(ps, item)
		end,
	}
end
