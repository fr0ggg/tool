-- SPINACI (stella J, buff): i colpi piu' forti restano. In piu' davanti a te salta il coperchio della
-- scatola di spinaci, "GNAM! FORZA!", e accanto al nemico spunta da terra un BRACCIONE fatto di foglie di
-- spinaci, tutto muscoli, col gomito piantato per terra. Ha voglia di gareggiare: "SFIDA COL PAVIMENTO!".
-- Sbatte la mano per terra vicino al nemico ("TAC!") e spinge, trema, il terreno si crepa (il cerchio e'
-- l'avviso)... finche' il pavimento si arrende, "HAI VINTO TU!", e l'onda d'urto lo fa saltare per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPINACH = Color3.fromRGB(40, 120, 40)
	local LEAF = Color3.fromRGB(80, 170, 70)
	local STEEL = Color3.fromRGB(200, 205, 210)
	local CRACK = Color3.fromRGB(60, 45, 35)

	local function contest(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or SPINACH
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, LEAF)
		local d = S.dir(u, ps.aim)
		local sd = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(G.pos(u) + d * 3 + sd * 1.5)
		local can = S.prop("can", "tin", { cG, cS }, 1.8)
		S.place(can, CFrame.new(C + UP * 0.9))
		S.remove(can, 2.2)
		local okL, lid = pcall(S.lid, can, { size = Vector3.new(1.5, 0.15, 1.5), color = cS })
		G.after(0.15, function()
			if okL and lid then
				lid:open(0.25, 130)
			end
			S.show("props", C + UP * 2, { c = LEAF, n = 5, mode = "wedge" })
		end, "spinaci coperchio")
		S.say(u.model, "GNAM! FORZA!", cG, 0.6)
		G.after(0.35, function()
			local e = S.enemy(u, 45)
			if not (e and u.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			local side = G.flatDir(P, G.pos(u))
			side = Vector3.new(-side.Z, 0, side.X)
			if side.Magnitude < 0.1 then
				side = sd
			end
			local E = P + side * 3
			local L = 2.5
			local fore = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.3, 1.3), color = cG, mat = "Grass", life = L })
			local upper = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.5, 1.5), color = cG, mat = "Grass", life = L })
			local bicep = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = LEAF, mat = "Grass", life = L })
			local hand = S.part({ size = Vector3.new(1.8, 0.8, 1.6), color = LEAF, mat = "Grass", life = L })
			local cracks = {}
			for i = 1, 3 do
				cracks[i] = S.part({ size = Vector3.new(0.3, 0.08, 0.2), color = CRACK, transp = 1, life = L })
			end
			-- rise: uscita da terra; th: inclinazione dell'avambraccio (0 = dritto, 1.45 = mano a terra); sh: tremito
			local st = { rise = 0, th = 0.15, sh = 0, crack = 0 }
			local Sh = E + side * 2.6
			S.loop(function(dt, t)
				if not fore.Parent then
					return false
				end
				local down = UP * (-4 * (1 - st.rise))
				local jit = side * math.sin(t * 50) * 0.12 * st.sh
				local el = E + UP * 0.6 + down + jit
				local hp = el + (UP * math.cos(st.th) - side * math.sin(st.th)) * 3.6
				fore.CFrame = CFrame.lookAt((el + hp) / 2, hp) * CFrame.Angles(0, math.pi / 2, 0)
				local sp = Sh + UP * 1.6 + down + jit
				upper.CFrame = CFrame.lookAt((el + sp) / 2, sp) * CFrame.Angles(0, math.pi / 2, 0)
				bicep.Size = Vector3.new(2.2, 2.2, 2.2) * (1 + 0.15 * st.sh * math.abs(math.sin(t * 9)))
				bicep.CFrame = CFrame.new((el + sp) / 2 + UP * 0.7)
				hand.CFrame = CFrame.lookAt(hp, hp - side)
				for i = 1, 3 do
					local a = (i - 2) * 0.7
					local dirc = (-side * math.cos(a) + Vector3.new(-side.Z, 0, side.X) * math.sin(a))
					local len = 0.2 + 5 * st.crack
					local A = E - side * 3.4 + UP * 0.06
					cracks[i].Transparency = st.crack > 0 and 0 or 1
					cracks[i].Size = Vector3.new(0.3, 0.08, len)
					cracks[i].CFrame = CFrame.lookAt(A + dirc * len / 2, A + dirc * len)
				end
				return true
			end, L)
			S.anim(0.35, function(a)
				st.rise = S.ease.back(a)
			end)
			S.show("bubble", E + UP * 6, { tx = "SFIDA COL PAVIMENTO!", c = cG })
			S.warn(P, 3, 0.75, c)
			S.seq({
				{ 0.5, function()
					S.anim(0.25, function(a)
						st.th = 0.15 + 1.3 * a * a
					end)
				end },
				{ 0.75, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 4.5, { tx = "TAC!", c = LEAF, size = 1 })
					S.hit(u, P, 3, 3 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
					S.warn(P, 4.5, 0.65, c)
					S.anim(0.6, function(a)
						st.sh = a
						st.crack = a
					end)
					S.say(E + UP * 4, "NNNGH...!", cG, 0.5)
				end },
				{ 1.4, function()
					st.sh = 0
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6.5, { tx = "HAI VINTO TU!", c = cG, size = 1.2 })
					S.fx("quake", { pos = P, r = 4.5 })
					S.show("ring", P + UP * 0.3, { c = LEAF, r = 5 })
					S.shake(P, 0.6)
					S.hit(u, P, 4.5, 10 * k, { knock = 14, up = 18, fx = item.fx, bag = bag })
				end },
				{ 1.8, function()
					for _, p in ipairs({ fore, upper, bicep, hand, cracks[1], cracks[2], cracks[3] }) do
						S.fade(p, 0.4)
					end
					if u.alive then
						S.say(u.model, "CHE FOGLIE D'ACCIAIO!", cG, 0.6)
					end
				end },
			})
		end, "spinaci")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			contest(ps, item)
		end,
	}
end
