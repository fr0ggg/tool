-- NODO MARINARO (stella P, trap): il nodo che si stringe alla caviglia resta. In piu' parte la LEZIONE DI
-- NODI: il capo della cima, con due orecchie da coniglietto, esce dalla tana "1: IL CONIGLIO ESCE...", gira
-- tutto attorno al nemico "2: ...GIRA ATTORNO ALL'ALBERO (L'ALBERO SEI TU!)" e "3: ...RIENTRA NELLA TANA".
-- "STRINGI!": il cappio si chiude (il cerchio e' l'avviso). Poi la cima si lega a una bitta e lo strattona
-- due volte come una barca all'ormeggio: "ORMEGGIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(225, 200, 150)
	local IRON = Color3.fromRGB(70, 75, 85)
	local N = 10

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len + 0.2, 0.35, 0.35)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or ROPE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Bt = S.ground(P - d * 6)
				local L = 3.6
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ color = cR, transp = 1, life = L })
				end
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, life = L })
				local ears = { S.part({ size = Vector3.new(0.2, 0.9, 0.35), color = cR, life = L }), S.part({ size = Vector3.new(0.2, 0.9, 0.35), color = cR, life = L }) }
				local st = { R = 4, a = 0, shown = 0, y = 1.2 }
				local function at(i, R)
					local an = st.a0 + (i / N) * math.pi * 2
					return P + Vector3.new(math.cos(an) * R, st.y, math.sin(an) * R)
				end
				st.a0 = math.atan2(-d.Z, -d.X)
				S.loop(function(dt, t)
					if not tip.Parent then
						return false
					end
					for i = 1, N do
						bar(segs[i], at(i - 1, st.R), at(i, st.R))
						segs[i].Transparency = (i <= st.shown) and 0 or 1
					end
					local an = st.a0 + st.a * math.pi * 2
					local tp = P + Vector3.new(math.cos(an) * st.R, st.y + 0.3 + math.abs(math.sin(t * 12)) * 0.4, math.sin(an) * st.R)
					local fwd = Vector3.new(-math.sin(an), 0, math.cos(an))
					local F = CFrame.lookAt(tp, tp + fwd)
					tip.CFrame = F
					ears[1].CFrame = F * CFrame.new(-0.2, 0.7, 0.1) * CFrame.Angles(0, 0, 0.25)
					ears[2].CFrame = F * CFrame.new(0.2, 0.7, 0.1) * CFrame.Angles(0, 0, -0.25)
					return S.alive(rec)
				end, L)
				local steps = { { 0, "1: IL CONIGLIO ESCE..." }, { 0.4, "2: GIRA ATTORNO ALL'ALBERO" }, { 0.8, "3: ...E RIENTRA NELLA TANA" } }
				for i = 1, 3 do
					G.after(steps[i][1], function()
						S.show("label", P + UP * (6 + i * 0.7), { tx = steps[i][2], c = cR, size = 0.7 })
					end, "nodo lezione")
				end
				G.after(0.5, function()
					S.say(P + UP * 4, "L'ALBERO SEI TU!", c, 0.6)
				end, "nodo albero")
				S.anim(1.1, function(a)
					st.a = a
					st.shown = math.floor(a * N + 0.5)
				end)
				S.warn(P, 4, 1.2, c)
				local bitt = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4), cf = CFrame.new(Bt + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2), color = IRON, mat = "Metal", life = L })
				local cap = S.part({ size = Vector3.new(2.6, 0.4, 0.6), cf = CFrame.new(Bt + UP * 1.7), color = IRON, mat = "Metal", life = L })
				local line = S.part({ color = cR, transp = 1, life = L })
				S.seq({
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.R = 4 - 3.1 * a
							st.y = 1.2 - 0.4 * a
						end)
						S.show("label", P + UP * 6, { tx = "STRINGI!", c = c, size = 1.2 })
						S.hit(u, P, 4, 6 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						line.Transparency = 0
						bar(line, Bt + UP * 1.4, P + UP * 0.9)
						S.say(cap, "ALLA BITTA!", IRON, 0.6)
						S.warn(P, 3, 0.65, c)
					end },
				})
				-- due strattoni: verso la bitta, come una barca ormeggiata
				for j = 1, 2 do
					G.after(1.4 + j * 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (5 + j), { tx = (j == 1) and "TIRA!" or "ORMEGGIATO!", c = cR, size = 0.9 + j * 0.2 })
						S.show("ring", P, { c = cR, r = 3, n = 2 })
						S.hit(u, P + d * 3, 5, (3 + j * 3) * k, { knock = 10 + j * 6, fx = item.fx, bag = rec })
					end, "nodo strattone")
				end
				G.after(3.1, function()
					for i = 1, N do
						S.fade(segs[i], 0.3)
					end
					for _, p in ipairs({ tip, ears[1], ears[2], bitt, cap, line }) do
						S.fade(p, 0.3)
					end
				end, "nodo via")
			end, "nodo_marinaro")
		end,
	}
end
