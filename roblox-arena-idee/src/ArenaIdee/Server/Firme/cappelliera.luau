-- CAPPELLIERA (stella Q, trap): chi apre la scatola si becca un cappello a molla, come sempre. In piu'
-- accanto al nemico spunta una cappelliera gigante a righe che apre il coperchio: "PROVALI TUTTI!". I
-- cappelli gli saltano in testa uno dopo l'altro (il cerchio e' l'avviso), un cilindro, una bombetta, un
-- basco e un berrettino, e la pila gli resta sulla testa e traballa dovunque vada: "TI STA BENISSIMO!".
-- Ma sono troppi: "TROPPI CAPPELLI!", la torre crolla e lo trascina giu' con se': "PATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 185)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local HATS = {
		{ Color3.fromRGB(40, 40, 45), "Cylinder", Vector3.new(2.2, 2, 2), 0.9 },
		{ Color3.fromRGB(120, 80, 50), "Ball", Vector3.new(2, 2, 2), 0.6 },
		{ Color3.fromRGB(200, 40, 60), "Cylinder", Vector3.new(0.6, 2.8, 2.8), 0.3 },
		{ Color3.fromRGB(60, 140, 230), "Ball", Vector3.new(1.7, 1.7, 1.7), 0.6 },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PINK
				local cB = item.colors[2] or BLACK
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local Bx = S.ground(P + side * 5)
				local box = S.part({ shape = "Cylinder", size = Vector3.new(3, 4, 4), color = cP, cf = CFrame.new(Bx + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), life = L })
				local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.1, 4.1), color = cB, cf = CFrame.new(Bx + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), life = L })
				local lid = S.lid(box, { size = Vector3.new(4.4, 0.5, 4.4), pos = Bx + UP * 3.2, color = cB, hinge = Bx + UP * 3.2 + side * 2.2, axis = "z" })
				S.fx("poof", { c = cP, pos = Bx, r = 3 })
				-- pila dei cappelli: seguono la testa del nemico e traballano
				local hats = {}
				local st = { n = 0, wob = 0.05, tip = 0, base = P }
				for i = 1, #HATS do
					local h = HATS[i]
					hats[i] = { p = S.part({ shape = h[2], size = h[3], color = h[1], transp = 1, life = L }), brim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.2, 3.2), color = h[1], transp = 1, life = L }), fly = nil }
				end
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					if e and e.alive and st.tip == 0 then
						st.base = S.ground(G.pos(e))
					end
					local y = 5
					for i = 1, #HATS do
						local h = hats[i]
						if not h.fly and i <= st.n then
							local wob = math.sin(t * 6 + i) * st.wob * i
							local cf = CFrame.new(st.base) * CFrame.Angles(0, 0, 0) * CFrame.fromAxisAngle(side, wob + st.tip) * CFrame.new(0, y, 0)
							h.p.CFrame = cf * CFrame.new(0, HATS[i][4], 0) * ((HATS[i][2] == "Cylinder") and CFrame.Angles(0, 0, math.pi / 2) or CFrame.new())
							h.brim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
						end
						y = y + HATS[i][4] * 2 + 0.3
					end
					return S.alive(rec)
				end, L)
				S.say(Bx + UP * 4, "PROVALI TUTTI!", cP, 0.8)
				S.warn(P, 3.4, 1, c)
				if lid and lid.open then
					lid:open(0.25, 110)
				end
				for i = 1, #HATS do
					G.after(0.4 + (i - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local h = hats[i]
						h.fly = true
						h.p.Transparency = 0
						h.brim.Transparency = 0
						local from = Bx + UP * 3
						S.anim(0.5, function(a)
							local p = from:Lerp(st.base + UP * (5 + i * 1.5), a) + UP * math.sin(a * math.pi) * 5
							h.p.CFrame = CFrame.new(p) * CFrame.Angles(a * 6, 0, 0)
							h.brim.CFrame = CFrame.new(p - UP * 0.5) * CFrame.Angles(a * 6, 0, math.pi / 2)
						end, function()
							h.fly = nil
							st.n = i
							st.wob = 0.03 + i * 0.02
							S.show("label", st.base + UP * (7 + i * 1.5), { tx = (i == #HATS) and "TI STA BENISSIMO!" or "PLOP!", c = HATS[i][1], size = 0.8 })
							if e and e.alive and u.alive then
								S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = rec })
							end
						end)
					end, "cappelliera")
				end
				S.seq({
					{ 2.2, function()
						S.say(st.base + UP * 13, "TROPPI CAPPELLI!", cB, 0.8)
						st.wob = 0.2
						S.warn(st.base, 4, 0.8, c)
						if lid and lid.close then
							lid:close(0.3)
						end
					end },
					{ 2.8, function()
						st.tip = 0.01
						local s0 = st.base
						S.anim(0.4, function(a)
							st.tip = 1.5 * a * a
							st.base = s0
						end)
					end },
					{ 3.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.base + UP * 6, { tx = "PATAPUM!", c = cP, size = 1.3 })
						S.shake(st.base, 0.4)
						S.hit(u, st.base, 4, 8 * k, { knock = 16, stun = 0.8, fx = item.fx, bag = rec })
						for i = 1, #HATS do
							S.fade(hats[i].p, 0.6)
							S.fade(hats[i].brim, 0.6)
						end
						S.fade(box, 0.6)
						S.fade(stripe, 0.6)
					end },
				})
			end, "cappelliera")
		end,
	}
end
