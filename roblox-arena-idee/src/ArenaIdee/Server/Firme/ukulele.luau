-- UKULELE (stella L, shoot): le note allegre che ti curano restano. Al primo colpo e poi ogni cinque sotto
-- il nemico si stende il manico di un ukulele gigante con le sue quattro corde, e dall'alto cala un enorme
-- CAPOTASTO a molla che si chiude su di lui: "CLAC! CAPOTASTO!". Tre pennate sempre piu' acute, "plin",
-- "plen", "PLIIN!", lo pizzicano e ti curano un po'. Poi la molla salta: "SPROING!" e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 170, 110)
	local SUN = Color3.fromRGB(255, 215, 60)
	local STEEL = Color3.fromRGB(70, 70, 80)
	local WORDS = { "plin", "plen", "PLIIN!" }

	local function capo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.ukuBusy = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cY = item.colors[2] or SUN
		local c = G.fxColor(item.fx, cY)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		S.part({ size = Vector3.new(5, 0.25, 15), color = cW, mat = "Wood", life = L, cf = S.face(P + UP * 0.12, side) })
		local strings = {}
		for i = 1, 4 do
			strings[i] = S.part({ size = Vector3.new(0.12, 0.12, 15), color = Color3.fromRGB(245, 245, 235), neon = true, life = L })
		end
		local armL = S.part({ size = Vector3.new(0.8, 6, 1.6), color = STEEL, mat = "Metal", life = L })
		local armR = S.part({ size = Vector3.new(0.8, 6, 1.6), color = STEEL, mat = "Metal", life = L })
		local coil = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.4, 1.4), color = cY, mat = "Metal", life = L })
		local st = { y = 14, ang = 0.6, buzz = 0 }
		S.loop(function(dt, t)
			if not armL.Parent then
				return false
			end
			for i = 1, 4 do
				local off = (i - 2.5) * 0.9 + math.sin(t * 70 + i) * 0.08 * st.buzz
				strings[i].CFrame = S.face(P + UP * 0.32 + d * off, side)
			end
			local top = CFrame.lookAt(P + UP * (st.y + 6.5), P + UP * (st.y + 6.5) + side)
			coil.CFrame = top * CFrame.Angles(0, math.pi / 2, 0)
			armL.CFrame = top * CFrame.new(0, 0, 0) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, -3, -0.9)
			armR.CFrame = top * CFrame.Angles(-st.ang, 0, 0) * CFrame.new(0, -3, 0.9)
			return t < L
		end, L)
		S.anim(0.5, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		S.warn(P, 3.5, 0.8, c)
		S.say(u.model, "UN ACCORDO!", cY, 0.6)
		local function strum(i)
			if not u.alive then
				return
			end
			st.buzz = 1
			S.anim(0.3, function(a)
				st.buzz = 1 - a
			end)
			S.show("label", P + UP * (6 + i), { tx = WORDS[i], c = c, size = 0.8 + i * 0.2 })
			S.show("glyphs", P + UP * 2, { tx = "♪", c = cY, n = 3, mode = "rise" })
			local n = S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = bag })
			if n > 0 then
				G.heal(u, 3, u)
				S.fx("heal", { amt = 3, pos = G.pos(u) })
			end
		end
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.ang = 0.6 - 0.5 * a
				end)
				S.show("label", P + UP * 8, { tx = "CLAC! CAPOTASTO!", c = cY, size = 1.1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.15, function()
				strum(1)
			end },
			{ 1.45, function()
				strum(2)
			end },
			{ 1.75, function()
				strum(3)
				S.warn(P, 4.5, 0.6, c)
				S.anim(0.55, function(a)
					st.ang = 0.1 + math.sin(a * 40) * 0.04
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.ang = 0.1 + 1.1 * a
					st.y = 9 * a
				end)
				S.show("label", P + UP * 7, { tx = "SPROING!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = cY, r = 5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 20, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				S.fade(armL, 0.3)
				S.fade(armR, 0.3)
				S.fade(coil, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.ukuBusy or 0) then
				return
			end
			G.after(0.15, function()
				capo(ps, item, w)
			end, "ukulele")
		end,
	}
end
