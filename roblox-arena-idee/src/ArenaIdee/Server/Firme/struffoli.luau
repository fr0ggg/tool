-- STRUFFOLI (stella K, shoot): il ventaglio di palline al miele che incollano resta. Al primo colpo e poi
-- ogni quattro, sopra il nemico arriva un MESTOLINO DA MIELE gigante che gira in tondo e disegna per terra
-- un anello dorato (l'avviso): "UN FILO DI MIELE...". Nell'anello piovono le palline e gli costruiscono
-- addosso una MONTAGNOLA di struffoli che lo incolla, con le codette colorate sopra. Poi "ROTOLA!": esplode.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local HONEY = Color3.fromRGB(255, 185, 40)
	local WOOD = Color3.fromRGB(170, 115, 60)

	local function mound(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(230, 160, 50)
		local cH = item.colors[2] or HONEY
		local cR = item.colors[3] or Color3.fromRGB(220, 50, 60)
		local c = G.fxColor(item.fx, cH)
		local P = S.ground(G.pos(e))
		local R = 5
		local L = 3.3
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.4, 0.4), color = WOOD, mat = "Wood", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cH, neon = true, life = L })
		local drip = S.part({ size = Vector3.new(0.25, 6, 0.25), color = cH, neon = true, transp = 0.2, life = L })
		local st = { ang = 0, y = 7 }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			local hp = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * st.y
			head.CFrame = CFrame.new(hp)
			stick.CFrame = CFrame.new(hp + UP * 2.4) * Z90
			drip.Size = Vector3.new(0.25, math.max(0.2, st.y - 0.5), 0.25)
			drip.CFrame = CFrame.new(hp - UP * (st.y / 2 + 0.3))
			return t < L - 0.05
		end, L)
		S.say(head, "UN FILO DI MIELE...", cH, 1)
		S.warn(P, R, 1.25, c)
		local drops = {}
		S.anim(1.0, function(a)
			st.ang = a * math.pi * 2
			local n = math.floor(a * 8)
			for i = #drops + 1, n do
				local an = i / 8 * math.pi * 2
				drops[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 2.2), color = cH, neon = true, transp = 0.2, cf = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * R + UP * 0.1) * Z90, life = 2.6 })
			end
		end)
		local balls = {}
		S.seq({
			{ 1.0, function()
				st.y = 10
				drip.Transparency = 1
				S.show("label", P + UP * 8, { tx = "MONTAGNOLA!", c = cB, size = 1.1 })
				for i = 1, 10 do
					local lvl = (i <= 5) and 0 or ((i <= 8) and 1 or 2)
					local an = i * 2.4
					local rr = (lvl == 0) and 1.8 or ((lvl == 1) and 1.1 or 0.4)
					local to = P + Vector3.new(math.cos(an), 0, math.sin(an)) * rr + UP * (0.7 + lvl * 1.3)
					local b = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = (i % 3 == 0) and cR or cB, cf = CFrame.new(to + UP * 12), life = 2.3 })
					balls[i] = { p = b, to = to }
					S.fly(b, to + UP * 12, to, 0.2 + i * 0.03, 0)
				end
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.fx("pop", { c = cH, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.5, 6 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = w })
			end },
			{ 1.6, function()
				S.show("confetti", P + UP * 4, { c = cR, c2 = Color3.fromRGB(80, 200, 90), n = 16 })
				S.say(P + UP * 5, "CODETTE!", cR, 0.7)
			end },
			{ 2.0, function()
				S.warn(P, 6, 0.65, c)
				S.fade(stick, 0.3)
				S.fade(head, 0.3)
			end },
			{ 2.65, function()
				S.show("label", P + UP * 6, { tx = "ROTOLA!", c = cH, size = 1.3 })
				for i = 1, #balls do
					local b = balls[i]
					if b.p.Parent then
						local out = G.flatDir(P, b.to)
						if out.Magnitude < 0.1 then
							out = Vector3.new(1, 0, 0)
						end
						S.fly(b.p, b.to, S.ground(P + out * 7) + UP * 0.6, 0.4, 3, function()
							S.fade(b.p, 0.3)
						end)
					end
				end
				for i = 1, #drops do
					S.fade(drops[i], 0.4)
				end
				if u.alive then
					S.hit(u, P, 6, 5 * k, { knock = 20, up = 10, fx = item.fx, bag = w })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.struffT or -10) < 3.3 then
				return
			end
			w.struffT = G.now()
			G.after(0.15, function()
				mound(ps, item, w)
			end, "struffoli")
		end,
	}
end
