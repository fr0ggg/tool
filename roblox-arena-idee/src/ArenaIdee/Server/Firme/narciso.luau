-- NARCISO (stella N, buff): i colpi che ti arrivano tornano a chi li ha tirati, come sempre. In piu'
-- accanto al nemico spunta un NARCISO gigante, educatissimo, con la sua trombetta arancione. Fa
-- l'inchino: "BUONGIORNO!"... e la testa pesante gli arriva in testa, "TOC!". "PREGO, PREGO!", secondo
-- inchino, "TOC!". Per salutare fa l'inchino piu' profondo di tutti: "ARRIVEDERCI!", "BONK!", e gli
-- soffia addosso una nuvola di polline (ogni inchino ha il suo cerchio d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local STEM = Color3.fromRGB(70, 150, 60)

	local function bow(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 5.2
		local H = 7
		local L = 3.5
		local st = { h = 0, tilt = 0 }
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = STEM, life = L })
		local leaf = S.part({ shape = "Wedge", size = Vector3.new(0.3, 3.5, 1.2), color = STEM, life = L,
			cf = CFrame.lookAt(B + UP * 1.75, B + UP * 1.75 + side) })
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.7, 1.7), color = cO, life = L })
		local pet = {}
		for i = 1, 6 do
			pet[i] = S.part({ size = Vector3.new(1, 1.9, 0.2), color = cY, life = L })
		end
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local th = st.tilt + math.sin(t * 3) * 0.04
			local up = UP * math.cos(th) - side * math.sin(th)
			local h = math.max(0.3, H * st.h)
			local top = B + up * h
			stem.Size = Vector3.new(h, 0.6, 0.6)
			stem.CFrame = CFrame.lookAt(B + up * (h / 2), top) * CFrame.Angles(0, math.pi / 2, 0)
			local face = -side * math.cos(th) - UP * math.sin(th)
			local hc = CFrame.lookAt(top, top + face)
			local s = math.max(0.1, st.h)
			cup.CFrame = hc * CFrame.new(0, 0, -0.8 * s) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 6 do
				pet[i].CFrame = hc * CFrame.Angles(0, 0, i * math.pi / 3) * CFrame.new(0, 1.3 * s, 0.1)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.h = S.ease.back(a)
		end)
		S.fx("spawn", { pos = B, r = 2, c = cY })
		local function inchino(t0, text, tilt, dmg, opts, label, wr)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.say(B + UP * (H + 2), text, cY, 0.7)
				S.warn(P, wr, 0.6, c)
			end, "narciso saluto")
			G.after(t0 + 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.14, function(a)
					st.tilt = tilt * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = label, c = cO, size = (dmg > 6) and 1.3 or 0.9 })
					opts.fx = item.fx
					opts.bag = bag
					S.hit(u, P, wr, dmg * k, opts)
					S.anim(0.3, function(a)
						st.tilt = tilt * (1 - S.ease.out(a))
					end)
				end)
			end, "narciso inchino")
		end
		inchino(0.2, "BUONGIORNO!", 0.92, 5, { knock = 6, stun = 0.4 }, "TOC!", 3)
		inchino(1.0, "PREGO, PREGO!", 0.92, 5, { knock = 6, stun = 0.4 }, "TOC!", 3)
		inchino(1.8, "ARRIVEDERCI!", 1.0, 9, { knock = 30, up = 18, stun = 0.5 }, "BONK!", 3.6)
		G.after(2.6, function()
			S.show("sparkle", P + UP * 3, { c = cY, n = 14, r = 3 })
			S.fx("poof", { pos = P + UP * 2, r = 3.5, c = cY })
		end, "narciso polline")
		G.after(3, function()
			S.say(B + UP * (H + 2), "CHE MANIERE!", cO, 0.5)
			S.fade(stem, 0.4)
			S.fade(leaf, 0.4)
			S.fade(cup, 0.4)
			for i = 1, 6 do
				S.fade(pet[i], 0.4)
			end
		end, "narciso via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				bow(ps, item)
			end, "narciso")
		end,
	}
end
