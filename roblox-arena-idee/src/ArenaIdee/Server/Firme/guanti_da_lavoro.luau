-- GUANTI DA LAVORO (stella T, melee): i pugni coi guanti spessi restano. Al primo colpo e poi ogni quattro
-- sotto il nemico spunta da terra un BULLONE gigante col suo DADO A FARFALLA, e due guantoni gialli ci si
-- aggrappano alle alette: "STRINGIAMO!". Girano, "CRIC! CRIC!", il dado scende e lui resta bloccato li'
-- (il cerchio e' l'avviso). Poi "E ORA... MOLLA!": i guanti lo svitano a tutta velocita', il dado si
-- sfila e vola via girando come un'elica giocattolo, "FRRRR!", portandoselo su. I guanti: "BATTI CINQUE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(165, 170, 180)
	local DARK = Color3.fromRGB(95, 100, 110)
	local GLOVE = Color3.fromRGB(245, 200, 40)
	local CUFF = Color3.fromRGB(150, 95, 50)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.wingT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GLOVE
		local cC = item.colors[2] or CUFF
		local c = G.fxColor(item.fx, cG)
		local U = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local bolt = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.6, 1.6), color = DARK, mat = "DiamondPlate", life = L })
		local nut = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3, 3), color = STEEL, mat = "Metal", life = L })
		local wings, gl = {}, {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(2.6, 2, 0.4), color = STEEL, mat = "Metal", life = L })
			gl[i] = {
				S.part({ size = Vector3.new(1.6, 1.8, 1), color = cG, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(0.5, 1, 0.6), color = cG, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(1.8, 0.8, 1.2), color = cC, mat = "Fabric", life = L }),
			}
		end
		-- y = quota del dado, rot = rotazione, rise = bullone fuori da terra, grip = guanti sulle alette (0..1)
		local st = { y = 1.5, rot = 0, rise = 0, grip = 0, gone = false }
		local home = { U + side * 3 + UP * 3, U - side * 3 + UP * 3 }
		S.loop(function()
			if not nut.Parent then
				return false
			end
			local sink = -4 * (1 - st.rise)
			bolt.CFrame = CFrame.new(P + UP * (1 + sink)) * V
			local N = CFrame.new(P + UP * (st.y + sink)) * CFrame.Angles(0, st.rot, 0)
			nut.CFrame = N * V
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				local Wc = N * CFrame.new(sg * 2.6, 0.6, 0)
				wings[i].CFrame = Wc
				local wp = Wc.Position + UP * 1.4
				local hp = home[i]:Lerp(wp, st.grip)
				if st.gone then
					hp = home[i]
				end
				local G1 = CFrame.lookAt(hp, hp + UP * 0.01 + d)
				gl[i][1].CFrame = G1
				gl[i][2].CFrame = G1 * CFrame.new(sg * 0.9, 0.2, 0)
				gl[i][3].CFrame = G1 * CFrame.new(0, 1.2, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.anim(0.4, function(a)
			st.grip = S.ease.out(a)
		end)
		S.say(P + UP * 6, "STRINGIAMO!", cG, 0.7)
		S.warn(P, 3.5, 0.8, c)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.6, function(a)
					st.rot = a * math.pi * 2
					st.y = 1.5 - 0.8 * a
				end)
				S.show("label", P + UP * 5, { tx = "CRIC! CRIC!", c = STEEL, size = 0.9 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				S.say(P + UP * 6, "E ORA... MOLLA!", cG, 0.7)
				S.warn(P, 3.8, 0.75, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				st.grip = 1
				local r0 = st.rot
				S.anim(0.25, function(a)
					st.rot = r0 - a * math.pi * 4
				end, function()
					st.gone = true
					local r1 = st.rot
					local y0 = st.y
					S.anim(0.7, function(a)
						st.rot = r1 - a * math.pi * 10
						st.y = y0 + 16 * S.ease.out(a)
					end, function()
						S.fade(nut, 0.2)
						S.fade(wings[1], 0.2)
						S.fade(wings[2], 0.2)
					end)
				end)
				S.show("label", P + UP * 7, { tx = "FRRRR!", c = STEEL, size = 1.2 })
				S.show("ring", P + UP * 1, { c = cG, r = 5 })
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.8, 7 * k, { knock = 4, up = 38, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.say(gl[1][1], "BATTI CINQUE!", cG, 0.5)
				local mid = (home[1] + home[2]) / 2
				home[1] = mid + side * 0.8
				home[2] = mid - side * 0.8
				S.show("label", mid + UP * 2, { tx = "CIAF!", c = cG, size = 0.8 })
			end },
			{ 3.05, function()
				S.fade(bolt, 0.3)
				for i = 1, 2 do
					for j = 1, 3 do
						S.fade(gl[i][j], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.wingT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
