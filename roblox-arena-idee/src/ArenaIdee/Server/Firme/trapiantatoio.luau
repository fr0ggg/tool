-- TRAPIANTATOIO (stella Q, melee): le due palettate veloci restano. Al primo colpo e poi ogni quarto
-- accanto al nemico spunta una PALETTA GIGANTE che lo scambia per una piantina da rinvasare: "UN BEL
-- BUCO..." scava tre volte e gli tira addosso tre zolle di terra (il cerchio e' l'avviso), che gli fanno
-- un monticello attorno ai piedi. Poi si gira e lo pressa col dorso: "PAT... PAT-PAT! BEN PRESSATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local GREEN = Color3.fromRGB(60, 150, 70)
	local SOIL = Color3.fromRGB(95, 65, 40)

	local function plant(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.trowT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, SOIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P + side * 5
		local L = 3.2
		local blade = S.part({ size = Vector3.new(2.6, 0.25, 3.4), color = cS, mat = "Metal", life = L })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(2.6, 0.25, 1.2), color = cS, mat = "Metal", life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = cG, life = L })
		local mound = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SOIL, mat = "Ground", life = L })
		mound.CFrame = CFrame.new(P)
		-- st.pos = dove sta la paletta, st.pitch = inclinazione (positivo = punta in giu')
		local st = { pos = H + UP * 4, pitch = 0.4, look = -side }
		S.loop(function()
			if not blade.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(-st.pitch, 0, 0)
			blade.CFrame = cf
			tip.CFrame = cf * CFrame.new(0, 0, -2.3) * CFrame.Angles(0, math.pi, 0)
			handle.CFrame = cf * CFrame.new(0, 0, 3.2) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.say(H + UP * 6, "UN BEL BUCO...", cG, 0.7)
		S.warn(P, 3.4, 1.4, c)
		-- una palettata: affonda, solleva e lancia la zolla sul nemico
		local function scoop(t0, n)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.pos = H + UP * (4 - 3.4 * a)
					st.pitch = 0.4 + 0.6 * a
				end, function()
					S.show("props", H + UP, { mode = "cube", c = SOIL, n = 4, size = 0.4 })
					S.anim(0.15, function(a)
						st.pos = H + UP * (0.6 + 3.4 * a)
						st.pitch = 1 - 1.4 * a
					end)
					local clod = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SOIL, mat = "Ground", life = 1 })
					S.fly(clod, H + UP * 3, P + UP * 1.5, 0.4, 3, function()
						S.remove(clod)
						if not u.alive then
							return
						end
						local m = 1.2 + n * 1.1
						mound.Size = Vector3.new(m * 2, m, m * 2)
						mound.CFrame = CFrame.new(P)
						S.show("label", P + UP * 4, { tx = "SPLOF!", c = SOIL, size = 0.7 })
						S.hit(u, P, 3.4, 3 * k, { slow = 1, knock = 2, fx = item.fx, bag = bag })
					end)
				end)
			end, "trapiantatoio palettata")
		end
		scoop(0.15, 1)
		scoop(0.55, 2)
		scoop(0.95, 3)
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 7, "PAT...", cS, 0.6)
			S.warn(P, 4, 0.75, c)
			local from = st.pos
			S.anim(0.3, function(a)
				st.pos = from:Lerp(P + UP * 6, a)
				st.pitch = -0.4 * (1 - a)
				st.look = (-side):Lerp(d, a).Unit
			end)
		end, "trapiantatoio gira")
		G.after(2.35, function()
			if not u.alive then
				return
			end
			S.anim(0.1, function(a)
				st.pos = P + UP * (6 - 4.8 * a)
			end, function()
				S.show("label", P + UP * 6, { tx = "PAT-PAT!", c = cS, size = 1.2 })
				S.fx("thud", { pos = P, r = 4 })
				mound.Size = Vector3.new(7, 0.6, 7)
				S.hit(u, P, 4, 8 * k, { stun = 0.8, knock = 4, fx = item.fx, bag = bag })
				S.say(P + UP * 5, "BEN PRESSATO!", cG, 0.7)
			end)
		end, "trapiantatoio pressa")
		G.after(2.8, function()
			for _, p in ipairs({ blade, tip, handle, mound }) do
				S.fade(p, 0.3)
			end
		end, "trapiantatoio fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.trowT or 0) then
				return
			end
			G.after(0.1, function()
				plant(ps, item, w)
			end, "trapiantatoio")
		end,
	}
end
