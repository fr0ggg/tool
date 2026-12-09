-- ENCELADO (stella R, strike): i tre geyser di ghiaccio della luna di Saturno restano. In piu' davanti a te
-- si aprono quattro crepe azzurre parallele, le "strisce di tigre" di Encelado, che corrono per terra fino
-- al nemico (sono l'avviso). Sotto di lui la crepa sbuffa, "FSSS...", poi un getto di ghiaccio lo spara in
-- alto e lo tiene lassu' a ballonzolare come la pallina sul getto d'acqua: "IN EQUILIBRIO!". Poi la
-- pressione finisce, "PFFF...", e lui ricade su una lastra di ghiaccio che si spacca: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(200, 240, 255)
	local CYAN = Color3.fromRGB(90, 200, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or ICE
			local cC = item.colors[2] or CYAN
			local c = G.fxColor(item.fx, cC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = d:Cross(UP)
				local O = S.ground(G.pos(u) + d * 3)
				local len = math.max(4, Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude + 2)
				local L = 3.8
				local cracks = {}
				for i = 1, 4 do
					cracks[i] = S.part({ size = Vector3.new(0.45, 0.2, 0.1), color = cC, neon = true, life = L })
				end
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = cI, transp = 0.25, mat = "Ice", life = L })
				local cap = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cI, transp = 0.35, mat = "Ice", life = L })
				local slab = S.part({ size = Vector3.new(7, 0.6, 7), color = cI, transp = 0.2, mat = "Ice", life = L })
				-- cl = crepe (0..1), jh = altezza del getto, sy = lastra (sotto terra = -2)
				local st = { cl = 0, jh = 0, sy = -2 }
				S.loop(function(dt, t)
					if not jet.Parent then
						return false
					end
					for i = 1, 4 do
						local off = side * ((i - 2.5) * 1.3) + side * 0.25 * math.sin(i * 2.3)
						local l = len * st.cl
						local m = O + d * (l / 2) + off + UP * 0.12
						cracks[i].Size = Vector3.new(0.45, 0.2, math.max(0.1, l))
						cracks[i].CFrame = S.face(m, d)
					end
					local h = st.jh + (st.jh > 1 and 0.6 * math.sin(t * 14) or 0)
					jet.Size = Vector3.new(math.max(0.1, h), 3, 3)
					jet.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					cap.CFrame = CFrame.new(P + UP * math.max(-2.5, h))
					cap.Transparency = h > 1 and 0.35 or 1
					slab.CFrame = CFrame.new(P + UP * st.sy)
					return true
				end, L)
				S.anim(0.6, function(a)
					st.cl = S.ease.out(a)
				end)
				S.warn(P, 4, 0.9, c)
				S.say(P + UP * 6, "STRISCE DI TIGRE!", cC, 0.7)
				S.seq({
					{ 0.6, function()
						S.say(P + UP * 4, "FSSS...", cI, 0.4)
						S.show("smoke", P + UP * 0.5, { c = cI, n = 5, r = 2 })
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.jh = 12 * S.ease.out(a)
						end)
						S.fx("geyser", { c = cI, pos = P, r = 3 })
						S.show("label", P + UP * 7, { tx = "FSSSHHH!", c = cC, size = 1.2 })
						local _, list = S.hit(u, P, 4, 8 * k, { knock = 0, up = 32, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 1.3)
						end
					end },
					{ 1.35, function()
						S.say(P + UP * 16, "IN EQUILIBRIO!", cI, 0.8)
					end },
					{ 2.0, function()
						S.say(P + UP * 9, "PFFF...", cC, 0.5)
						S.warn(P, 4, 0.85, c)
						S.anim(0.45, function(a)
							st.sy = -2 + 2.25 * a
						end)
					end },
					{ 2.35, function()
						S.anim(0.4, function(a)
							st.jh = 12 * (1 - a)
						end)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CRAC!", c = cI, size = 1.4 })
						S.show("props", P + UP, { mode = "wedge", c = cI, n = 8, size = 0.6 })
						S.shake(P, 0.4)
						S.hit(u, P, 4, 6 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(slab, 0.4)
					end },
					{ 3.2, function()
						S.fade(jet, 0.3)
						S.fade(cap, 0.3)
						for i = 1, 4 do
							S.fade(cracks[i], 0.4)
						end
					end },
				})
			end, "encelado")
		end,
	}
end
