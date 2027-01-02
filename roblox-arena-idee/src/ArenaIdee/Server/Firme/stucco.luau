-- STUCCO (stella I, melee): le spalmate appiccicose restano. Al primo colpo e poi ogni quattro lanci
-- una palla di stucco ai piedi del nemico, "SPLOT!" (il cerchio e' l'avviso): lo stucco gli cresce
-- attorno fino alla vita e lo blocca come una colonnina, "STUCCATO!". Poi dal lato arriva una spatola
-- gigante che si prepara ("RASATURA...") e passa di taglio a pareggiare il muro: la colonna va in
-- briciole e il nemico vola via, "LISCIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUTTY = Color3.fromRGB(240, 236, 225)

	local function plaster(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or Color3.fromRGB(185, 190, 200)
		local cP = G.fxColor(item.fx, item.colors[2] or PUTTY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 2.8 * sz
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6) * sz, color = cP, mat = "Concrete", life = 3 })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), color = cP, mat = "Concrete", transp = 1, life = 3 })
		local blade = S.part({ size = Vector3.new(0.2, 2.2, 3.6) * sz, color = cS, mat = "Metal", transp = 1, life = 3 })
		local grip = S.part({ size = Vector3.new(0.6, 0.6, 2.4) * sz, color = Color3.fromRGB(70, 50, 35), mat = "Wood", transp = 1, life = 3 })
		local st = { h = 0.1, bx = -7 }
		S.loop(function()
			if not col.Parent then
				return false
			end
			col.Size = Vector3.new(st.h, R * 2, R * 2)
			col.CFrame = CFrame.new(P + UP * (st.h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local bp = P + side * st.bx + UP * 2.2
			blade.CFrame = CFrame.lookAt(bp, bp + d) * CFrame.Angles(0, math.pi / 2, 0)
			grip.CFrame = CFrame.lookAt(bp, bp + d) * CFrame.new(0, 0, 2.6 * sz)
			return true
		end, 3)
		S.warn(P, R, 0.9, cP)
		S.say(u.model, "UN PO' DI STUCCO?", cP, 0.7)
		S.fly(blob, G.pos(u) + UP * 1.5, P + UP * 0.6, 0.5, 6)
		S.seq({
			{ 0.5, function()
				S.remove(blob)
				col.Transparency = 0
				S.show("label", P + UP * 5, { tx = "SPLOT!", c = cP, size = 1 })
				S.anim(0.4, function(a)
					st.h = 0.1 + 3.6 * S.ease.back(a)
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STUCCATO!", c = cP, size = 1.1 })
				local _, list = S.hit(u, P, R, 5 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.4, 1, u)
				end
			end },
			{ 1.05, function()
				blade.Transparency = 0
				grip.Transparency = 0
				S.say(blade, "RASATURA...", cS, 0.7)
				S.warn(P, R + 0.5, 0.65, cS)
			end },
			{ 1.7, function()
				S.anim(0.25, function(a)
					st.bx = -7 + 14 * a
				end, function()
					S.fade(blade, 0.3)
					S.fade(grip, 0.3)
				end)
				S.anim(0.2, function(a)
					st.h = 3.7 * (1 - a) + 0.1
				end, function()
					S.remove(col)
				end)
				if not u.alive then
					return
				end
				S.show("props", P + UP * 2, { mode = "cube", c = cP, n = 14, size = 0.5 })
				S.show("label", P + UP * 6, { tx = "LISCIO!", c = cS, size = 1.2 })
				S.hit(u, P, R + 0.5, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			plaster(ps, item, w)
		end,
	}
end
