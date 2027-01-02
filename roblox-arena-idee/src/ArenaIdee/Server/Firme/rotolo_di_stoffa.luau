-- ROTOLO DI STOFFA (stella S, strike): l'onda di stoffa che rallenta resta. In piu' dal rotolo si stacca un
-- telo di stoffa che va verso il nemico facendo le CAPRIOLE: si ribalta su se stesso, "FLAP!", "FLAP!",
-- "FLAP!" (dove atterrera' si accende prima), e l'ultima capriola gli finisce addosso. Allora i bordi del
-- telo si alzano tutt'attorno e lo chiudono in un FAGOTTO col nodo in cima: "FAGOTTO!", e lui resta lento.
-- Il nodo traballa, "SI SCIOGLIE...", e il telo si riapre di colpo come un fiore: "SROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUX = Color3.fromRGB(230, 60, 160)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local PL = 5

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or FUX
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		local panel = S.part({ size = Vector3.new(6, 0.15, PL), color = cF, mat = "Fabric", life = L })
		local hem = S.part({ size = Vector3.new(6.05, 0.17, 0.5), color = cG, mat = "Fabric", life = L })
		-- telo con la cerniera in H, angolo th (0 = steso dietro la cerniera, pi = steso davanti)
		local function flipAt(H, th)
			local v = -d * math.cos(th) + UP * math.sin(th)
			local ctr = H + v * (PL / 2) + UP * 0.1
			local n = v:Cross(sd)
			local cf = CFrame.fromMatrix(ctr, sd, n)
			panel.CFrame = cf
			hem.CFrame = cf * CFrame.new(0, 0, PL / 2 - 0.25)
		end
		local H0 = P - d * 12.5
		flipAt(H0, 0)
		S.say(H0 - d * 2 + UP * 4, "CAPRIOLE!", cF, 0.6)
		for i = 1, 3 do
			local H = P - d * (12.5 - PL * (i - 1))
			local land = H + d * (PL / 2)
			S.seq({
				{ 0.05 + (i - 1) * 0.55, function()
					S.warn(land, 3, 0.55, c)
				end },
				{ 0.6 + (i - 1) * 0.55, function()
					S.anim(0.28, function(a)
						flipAt(H, math.pi * S.ease.inOut(a))
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", land + UP * 3, { tx = "FLAP!", c = cF, size = 0.6 + i * 0.15 })
						S.hit(u, land, 3, 4 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
					end)
				end },
			})
		end
		-- il fagotto: quattro bordi che si alzano attorno a lui
		local sides = { d, -d, sd, -sd }
		local walls = {}
		local knot
		local st = { phi = 0 }
		G.after(1.95, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			for i = 1, 4 do
				walls[i] = S.part({ size = Vector3.new(5, 4, 0.15), color = cF, mat = "Fabric", life = 2 })
			end
			knot = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cG, mat = "Fabric", transp = 1, life = 2 })
			S.loop(function(dt, t)
				if not walls[1].Parent then
					return false
				end
				local ph = st.phi
				for i = 1, 4 do
					local dv = sides[i]
					local hd = dv * math.cos(ph) + UP * math.sin(ph)
					local tg = UP:Cross(dv)
					walls[i].CFrame = CFrame.fromMatrix(P + dv * 2.5 + hd * 2 + UP * 0.1, tg, hd)
				end
				knot.CFrame = CFrame.new(P + UP * (4.4 + math.sin(t * 25) * 0.15 * st.phi)) * CFrame.Angles(0, t * 3, 0)
				return S.alive(rec)
			end, 2)
			S.warn(P, 3.5, 0.5, c)
			panel.Transparency = 1
			hem.Transparency = 1
			S.anim(0.4, function(a)
				st.phi = math.rad(112) * S.ease.back(a)
			end)
		end, "rotolo fagotto")
		G.after(2.45, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			if knot then
				knot.Transparency = 0
			end
			S.show("label", P + UP * 7, { tx = "FAGOTTO!", c = cG, size = 1.1 })
			S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 2.5, fx = item.fx, bag = rec })
			S.say(P + UP * 8, "SI SCIOGLIE...", cF, 0.6)
			S.warn(P, 4.5, 0.65, c)
		end, "rotolo nodo")
		G.after(3.1, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.anim(0.18, function(a)
				st.phi = math.rad(112) * (1 - S.ease.out(a))
			end)
			S.show("label", P + UP * 6, { tx = "SROTOLATO!", c = cF, size = 1.3 })
			S.show("confetti", P + UP * 2, { c = cF, c2 = cG, n = 14 })
			S.hit(u, P, 4.5, 7 * k, { knock = 20, up = 18, fx = item.fx, bag = rec })
			if knot then
				S.fly(knot, knot.Position, knot.Position + UP * 8, 0.4, 2)
			end
			for i = 1, #walls do
				S.fade(walls[i], 0.5)
			end
		end, "rotolo fine")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "rotolo")
		end,
	}
end
